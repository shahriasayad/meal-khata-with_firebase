import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../core/permissions/role_permissions.dart';
import '../../../../core/utils/app_easy_loading.dart';
import '../../../../data/models/mess_models.dart';
import '../../../../data/remote/firebase/firebase_auth_error_mapper.dart';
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

  static MealEntryScreenController get instance =>
      Get.isRegistered<MealEntryScreenController>()
      ? Get.find<MealEntryScreenController>()
      : Get.put(MealEntryScreenController());

  bool get canManageMeals =>
      _authViewModel.hasPermission(AppPermission.manageMeals);

  bool get isLoadingMeals => _viewModel.isMealsLoading.value;

  String? get mealsError => _viewModel.mealsError.value;

  String get dateStr => DateFormat('yyyy-MM-dd').format(selectedDate.value);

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
    });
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

  String formatValue(double value) => value == value.truncateToDouble()
      ? value.toInt().toString()
      : value.toString();

  double valueFor(String memberId) =>
      double.tryParse(textControllers[memberId]?.text.trim() ?? '') ?? 0.0;

  double memberMonthlyMeals(String memberId) =>
      _viewModel.memberMeals(memberId);

  double savedTotalForDate(DateTime date) {
    final key = DateFormat('yyyy-MM-dd').format(date);
    return _viewModel.mealEntries
        .where((e) => e.date == key)
        .fold(0.0, (sum, e) => sum + e.meals);
  }

  void setMemberMeal(String memberId, double value) {
    if (!_authViewModel.guardPermission(AppPermission.manageMeals)) return;
    final ctrl = controllerFor(memberId);
    ctrl.text = value > 0 ? formatValue(value) : '';
    inputRevision.value++;
  }

  void increment(String memberId, double step) {
    if (!_authViewModel.guardPermission(AppPermission.manageMeals)) return;
    final ctrl = controllerFor(memberId);
    final double current = valueFor(memberId);
    ctrl.text = formatValue(current + step);
    inputRevision.value++;
  }

  void decrement(String memberId, double step) {
    if (!_authViewModel.guardPermission(AppPermission.manageMeals)) return;
    final ctrl = controllerFor(memberId);
    final double current = valueFor(memberId);
    final double next = current - step;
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
      ctrl.text = formatValue(current + step);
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
    return total;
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

  double get estimatedDayCost => dailyTotalMeals * _viewModel.mealRate;

  void selectDate(DateTime date) {
    selectedDate.value = date;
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

  void copyPreviousDay() {
    if (!_authViewModel.guardPermission(AppPermission.manageMeals)) return;
    final DateTime previousDay = selectedDate.value.subtract(
      const Duration(days: 1),
    );
    final String previousDayStr = DateFormat('yyyy-MM-dd').format(previousDay);
    final List<MealEntry> found = _viewModel.mealEntries
        .where((entry) => entry.date == previousDayStr)
        .toList();
    if (found.isEmpty) {
      AppEasyLoading.showInfo('No meal records found for previous day.');
      return;
    }
    for (final member in _viewModel.members) {
      controllerFor(member.id).text = '';
    }
    for (final MealEntry entry in found) {
      controllerFor(entry.memberId).text = formatValue(entry.meals);
    }
    inputRevision.value++;
    AppEasyLoading.showSuccess('Copied meals from previous day.');
  }

  Future<void> saveMeals() async {
    if (!_authViewModel.guardPermission(AppPermission.manageMeals)) return;
    if (isSaving.value) return;

    final map = <String, double>{};
    for (final member in _viewModel.members) {
      map[member.id] = valueFor(member.id);
    }

    isSaving.value = true;
    if (_viewModel.isUsingFirestoreMeals) {
      unawaited(AppEasyLoading.showLoading('Saving meals...'));
    }
    try {
      await _viewModel.saveDayMealsAsync(dateStr, map);
      unawaited(
        AppEasyLoading.showSuccess('Meals saved for ${savedDateLabel()}.'),
      );
    } on RoleAuthorizationException catch (error) {
      unawaited(AppEasyLoading.showError(error.message));
    } on AppAuthException catch (error) {
      unawaited(AppEasyLoading.showError(error.message));
    } catch (_) {
      unawaited(
        AppEasyLoading.showError(
          'Unable to save meals. Check your connection and try again.',
        ),
      );
    } finally {
      isSaving.value = false;
    }
  }

  String formattedDateLabel() =>
      DateFormat('EEEE, dd MMMM yyyy').format(selectedDate.value);
  String shortMonthYearLabel() =>
      DateFormat('MMMM yyyy').format(selectedDate.value);
  String savedDateLabel() =>
      DateFormat('dd MMM yyyy').format(selectedDate.value);

  @override
  void onClose() {
    _mealsSyncWorker?.dispose();
    for (final controller in textControllers.values) {
      controller.dispose();
    }
    super.onClose();
  }
}
