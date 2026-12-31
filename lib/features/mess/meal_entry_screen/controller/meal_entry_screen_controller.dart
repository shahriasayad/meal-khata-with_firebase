import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../core/localization/khata_formatters.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/localization/locale_controller.dart';
import '../../../../core/permissions/role_permissions.dart';
import '../../../../core/utils/app_easy_loading.dart';
import '../../../../data/models/mess_models.dart';
import '../../../../data/remote/firebase/firebase_auth_error_mapper.dart';
import '../../../../data/repositories/meal_repository.dart';
import '../../../../data/repositories/role_repository.dart';
import '../../../../features/auth/view_models/auth_view_model.dart';
import '../../../../features/mess/view_models/mess_view_model.dart';

class MealEntryScreenController extends GetxController {
  MealEntryScreenController()
    : _viewModel = Get.find<MessViewModel>(),
      _authViewModel = Get.find<AuthViewModel>();

  final MessViewModel _viewModel;
  final AuthViewModel _authViewModel;
  final selectedDate = DateTime.now().obs;
  final isSaving = false.obs;
  final inputRevision = 0.obs;
  final Map<String, TextEditingController> textControllers = {};

  Worker? _mealsSyncWorker;
  Worker? _membersSyncWorker;

  static const double maxDailyMealsPerMember = 99.0;

  static MealEntryScreenController get instance =>
      Get.isRegistered<MealEntryScreenController>()
      ? Get.find<MealEntryScreenController>()
      : Get.put(MealEntryScreenController());

  bool get canManageMeals =>
      _authViewModel.hasPermission(AppPermission.manageMeals);

  bool get isLoadingMeals => _viewModel.isMealsLoading.value;

  String? get mealsError => _viewModel.mealsError.value;

  String get currencySymbol => _viewModel.currencySymbol.value;

  String get dateStr => DateFormat('yyyy-MM-dd').format(selectedDate.value);

  String get dateMonthKey => DateFormat('yyyy-MM').format(selectedDate.value);

  bool get isTodaySelected {
    final now = DateTime.now();
    final sel = selectedDate.value;
    return now.year == sel.year && now.month == sel.month && now.day == sel.day;
  }

  List<DateTime> get ribbonDays {
    final anchor = selectedDate.value;
    return List<DateTime>.generate(
      7,
      (index) => DateTime(anchor.year, anchor.month, anchor.day - 3 + index),
    );
  }

  List<Member> get members => _viewModel.members.toList();
  List<MealEntry> get mealEntries => _viewModel.mealEntries.toList();
  double get currentMealRate => _viewModel.mealRate;

  @override
  void onInit() {
    super.onInit();
    _mealsSyncWorker = ever(_viewModel.mealEntries, (_) {
      _syncControllersForSelectedDate();
      inputRevision.value++;
    });
    _membersSyncWorker = ever(_viewModel.members, (_) {
      _pruneStaleControllers();
      _syncControllersForSelectedDate();
      inputRevision.value++;
    });
  }

  void resetSessionState() {
    for (final ctrl in textControllers.values) {
      ctrl.dispose();
    }
    textControllers.clear();
    selectedDate.value = DateTime.now();
    inputRevision.value++;
  }

  void _pruneStaleControllers() {
    final activeIds = _viewModel.members.map((m) => m.id).toSet();
    final staleIds = textControllers.keys
        .where((id) => !activeIds.contains(id))
        .toList();
    for (final id in staleIds) {
      textControllers.remove(id)?.dispose();
    }
  }

  void retrySync() => _viewModel.retryMealSync();

  TextEditingController controllerFor(String memberId) {
    if (!textControllers.containsKey(memberId)) {
      final double value = _viewModel.getMeal(memberId, dateStr);
      textControllers[memberId] = TextEditingController(
        text: value > 0 ? formatValue(value) : '',
      );
    }
    return textControllers[memberId]!;
  }

  void _syncControllersForSelectedDate() {
    for (final entry in textControllers.entries) {
      final double value = _viewModel.getMeal(entry.key, dateStr);
      final nextText = value > 0 ? formatValue(value) : '';
      if (entry.value.text != nextText) {
        entry.value.text = nextText;
      }
    }
  }

  String formatValue(double value) {
    final normalized = MealRepository.normalizeMeals(value);
    if (normalized == normalized.truncateToDouble()) {
      return normalized.toInt().toString();
    }
    return normalized.toString();
  }

  double valueFor(String memberId) {
    final parsed =
        double.tryParse(textControllers[memberId]?.text.trim() ?? '') ?? 0.0;
    if (!parsed.isFinite || parsed <= 0) return 0.0;
    return MealRepository.normalizeMeals(
      parsed.clamp(0.0, maxDailyMealsPerMember).toDouble(),
    );
  }

  double memberMonthlyMeals(String memberId) =>
      _viewModel.memberMealsForMonth(memberId, dateMonthKey);

  double savedTotalForDate(DateTime date) {
    final key = DateFormat('yyyy-MM-dd').format(date);
    return _viewModel.dailyMealTotalForDate(key);
  }

  void setMemberMeal(String memberId, double value) {
    if (!_authViewModel.guardPermission(AppPermission.manageMeals)) return;
    final ctrl = controllerFor(memberId);
    final sanitized = MealRepository.normalizeMeals(
      value.clamp(0.0, maxDailyMealsPerMember).toDouble(),
    );
    ctrl.text = sanitized > 0 ? formatValue(sanitized) : '';
    inputRevision.value++;
  }

  void increment(String memberId, double step) {
    if (!_authViewModel.guardPermission(AppPermission.manageMeals)) return;
    final ctrl = controllerFor(memberId);
    final double current = valueFor(memberId);
    final double next = MealRepository.normalizeMeals(
      (current + step).clamp(0.0, maxDailyMealsPerMember).toDouble(),
    );
    ctrl.text = next > 0 ? formatValue(next) : '';
    inputRevision.value++;
  }

  void decrement(String memberId, double step) {
    if (!_authViewModel.guardPermission(AppPermission.manageMeals)) return;
    final ctrl = controllerFor(memberId);
    final double current = valueFor(memberId);
    final double next = MealRepository.normalizeMeals(current - step);
    if (next <= 0) {
      ctrl.text = '';
    } else {
      ctrl.text = formatValue(next);
    }
    inputRevision.value++;
  }

  void addToAllMembers(double step) {
    if (!_authViewModel.guardPermission(AppPermission.manageMeals)) return;
    for (final member in _viewModel.members) {
      final ctrl = controllerFor(member.id);
      final double current = valueFor(member.id);
      final double next = MealRepository.normalizeMeals(
        (current + step).clamp(0.0, maxDailyMealsPerMember).toDouble(),
      );
      ctrl.text = formatValue(next);
    }
    inputRevision.value++;
  }

  void notifyInputChanged() {
    inputRevision.value++;
  }

  double get dailyTotalMeals {
    inputRevision.value;
    double total = 0;
    for (final member in _viewModel.members) {
      total += textControllers.containsKey(member.id)
          ? valueFor(member.id)
          : _viewModel.getMeal(member.id, dateStr);
    }
    return MealRepository.normalizeMeals(total);
  }

  int get activeDinersCount {
    inputRevision.value;
    int count = 0;
    for (final member in _viewModel.members) {
      final val = textControllers.containsKey(member.id)
          ? valueFor(member.id)
          : _viewModel.getMeal(member.id, dateStr);
      if (val > 0) count++;
    }
    return count;
  }

  double get estimatedDayCost =>
      dailyTotalMeals * _viewModel.mealRateForMonth(dateMonthKey);

  void selectDate(DateTime date) {
    selectedDate.value = date;
    final targetMonth = DateFormat('yyyy-MM').format(date);
    if (_viewModel.selectedMonth.value != targetMonth) {
      _viewModel.setMonth(targetMonth);
    }
    _syncControllersForSelectedDate();
    inputRevision.value++;
  }

  void jumpToToday() {
    selectDate(DateTime.now());
  }

  void previousDay() {
    selectDate(selectedDate.value.subtract(const Duration(days: 1)));
  }

  void nextDay() {
    selectDate(selectedDate.value.add(const Duration(days: 1)));
  }

  Future<void> pickDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate.value,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      selectDate(picked);
    }
  }

  Future<void> copyPreviousDay() async {
    if (!_authViewModel.guardPermission(AppPermission.manageMeals)) return;
    final l10n = LocaleController.currentL10n;
    final DateTime previousDay = selectedDate.value.subtract(
      const Duration(days: 1),
    );
    final String previousDayStr = DateFormat('yyyy-MM-dd').format(previousDay);

    List<MealEntry> found;
    try {
      found = await _viewModel.fetchDailyMealsCached(previousDayStr);
    } catch (_) {
      found = _viewModel.mealEntries
          .where((entry) => entry.date == previousDayStr)
          .toList();
    }

    if (found.isEmpty) {
      unawaited(AppEasyLoading.showInfo(l10n.noPrevDayMealsFound));
      return;
    }
    for (final member in _viewModel.members) {
      controllerFor(member.id).text = '';
    }
    for (final MealEntry entry in found) {
      if (_viewModel.members.any((m) => m.id == entry.memberId)) {
        controllerFor(entry.memberId).text = formatValue(entry.meals);
      }
    }
    inputRevision.value++;
    unawaited(AppEasyLoading.showSuccess(l10n.copiedPrevDayMeals));
  }

  Future<void> saveMeals() async {
    if (!_authViewModel.guardPermission(AppPermission.manageMeals)) return;
    if (isSaving.value) return;
    final l10n = LocaleController.currentL10n;

    // Ensure the ViewModel is aligned to the selected date's month so diffing
    // against existing day meals is accurate and never duplicates/drops records.
    if (_viewModel.selectedMonth.value != dateMonthKey) {
      _viewModel.setMonth(dateMonthKey);
    }

    final map = <String, double>{};
    for (final member in _viewModel.members) {
      map[member.id] = valueFor(member.id);
    }

    isSaving.value = true;
    if (_viewModel.isUsingFirestoreMeals) {
      unawaited(AppEasyLoading.showLoading(l10n.savingMeals));
    }
    try {
      final changed = await _viewModel.saveDayMealsAsync(dateStr, map);
      if (changed) {
        unawaited(
          AppEasyLoading.showSuccess(l10n.mealsSavedForDate(savedDateLabel())),
        );
      } else {
        unawaited(AppEasyLoading.showInfo(l10n.noMealChangesToSave));
      }
    } on RoleAuthorizationException catch (error) {
      unawaited(
        AppEasyLoading.showError(KhataL10nMapper.errorMessage(error, l10n)),
      );
    } on AppAuthException catch (error) {
      unawaited(
        AppEasyLoading.showError(KhataL10nMapper.errorMessage(error, l10n)),
      );
    } catch (_) {
      unawaited(AppEasyLoading.showError(l10n.unableToSaveMeals));
    } finally {
      isSaving.value = false;
    }
  }

  String formattedDateLabel() => KhataFormatters.formatDateFull(
    selectedDate.value,
    LocaleController.currentLocale,
  );
  String shortMonthYearLabel() => KhataFormatters.formatMonthYear(
    selectedDate.value,
    LocaleController.currentLocale,
  );
  String savedDateLabel() => KhataFormatters.formatDateShort(
    selectedDate.value,
    LocaleController.currentLocale,
  );

  @override
  void onClose() {
    _mealsSyncWorker?.dispose();
    _membersSyncWorker?.dispose();
    for (final controller in textControllers.values) {
      controller.dispose();
    }
    super.onClose();
  }
}
