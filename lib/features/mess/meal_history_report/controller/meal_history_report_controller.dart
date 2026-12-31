import 'dart:async';

import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../data/models/mess_models.dart';
import '../../view_models/mess_view_model.dart';
import '../models/meal_history_report_data.dart';

class MealHistoryReportController extends GetxController {
  MealHistoryReportController() : _viewModel = Get.find<MessViewModel>();

  final MessViewModel _viewModel;
  final selectedMonth = DateFormat('yyyy-MM').format(DateTime.now()).obs;
  final reportData = Rxn<MealHistoryReportData>();
  final isFetchingMonth = false.obs;
  final monthFetchError = RxnString();
  final List<Worker> _workers = [];

  int _fetchRequestToken = 0;

  static MealHistoryReportController get instance =>
      Get.isRegistered<MealHistoryReportController>()
      ? Get.find<MealHistoryReportController>()
      : Get.put(MealHistoryReportController());

  @override
  void onInit() {
    super.onInit();
    final vmMonth = _viewModel.selectedMonth.value.trim();
    if (vmMonth.isNotEmpty) {
      selectedMonth.value = vmMonth;
    }
    _workers.add(ever(selectedMonth, (_) => _loadAndBuildReport()));
    _workers.add(ever(_viewModel.mealEntries, (_) => _rebuildIfCurrentMonth()));
    _workers.add(ever(_viewModel.members, (_) => _loadAndBuildReport()));
    _workers.add(ever(_viewModel.expenses, (_) => _rebuildIfCurrentMonth()));
    _loadAndBuildReport();
  }

  void resetSessionState() {
    _fetchRequestToken++;
    isFetchingMonth.value = false;
    monthFetchError.value = null;
    final vmMonth = _viewModel.selectedMonth.value.trim();
    selectedMonth.value = vmMonth.isNotEmpty
        ? vmMonth
        : DateFormat('yyyy-MM').format(DateTime.now());
    reportData.value = null;
  }

  String get monthLabel => _formatMonth(selectedMonth.value);

  String get currencySymbol => _viewModel.currencySymbol.value;

  bool get hasRows => reportData.value?.rows.isNotEmpty ?? false;

  bool get _isViewingLiveMonth =>
      selectedMonth.value.trim() == _viewModel.selectedMonth.value.trim();

  bool get isSyncLoading => _isViewingLiveMonth
      ? (_viewModel.isMealsLoading.value || _viewModel.isExpensesLoading.value)
      : isFetchingMonth.value;

  String? get syncError => _isViewingLiveMonth
      ? (_viewModel.mealsError.value ?? _viewModel.expensesError.value)
      : monthFetchError.value;

  void retrySync() {
    if (_isViewingLiveMonth) {
      if (_viewModel.mealsError.value != null) _viewModel.retryMealSync();
      if (_viewModel.expensesError.value != null) _viewModel.retryExpensesSync();
    } else {
      unawaited(_fetchHistoricalMonth(selectedMonth.value, forceRefresh: true));
    }
  }

  List<Member> get members => _viewModel.members.toList();

  void prevMonth() {
    selectedMonth.value = _shiftMonth(selectedMonth.value, -1);
  }

  void nextMonth() {
    selectedMonth.value = _shiftMonth(selectedMonth.value, 1);
  }

  void exportPdf() {
    final data = reportData.value;
    if (data == null) return;
    unawaited(_viewModel.exportMealHistoryReportPdf(data, share: false));
  }

  void sharePdf() {
    final data = reportData.value;
    if (data == null) return;
    unawaited(_viewModel.exportMealHistoryReportPdf(data, share: true));
  }

  void _rebuildIfCurrentMonth() {
    if (_isViewingLiveMonth || !_viewModel.isUsingFirestoreMeals) {
      _rebuildFromLists(
        monthKey: selectedMonth.value,
        monthMealEntries: _viewModel.mealsForMonth(selectedMonth.value),
        monthExpenses: _viewModel.expensesForMonth(selectedMonth.value),
      );
    }
  }

  void _loadAndBuildReport() {
    final monthKey = selectedMonth.value;
    final usesRemote =
        _viewModel.isUsingFirestoreMeals || _viewModel.isUsingFirestoreExpenses;
    if (!usesRemote || _isViewingLiveMonth) {
      monthFetchError.value = null;
      isFetchingMonth.value = false;
      _rebuildFromLists(
        monthKey: monthKey,
        monthMealEntries: _viewModel.mealsForMonth(monthKey),
        monthExpenses: _viewModel.expensesForMonth(monthKey),
      );
      return;
    }

    // One-time cached Firestore fetch for historical months (zero extra
    // real-time listeners).
    unawaited(_fetchHistoricalMonth(monthKey));
  }

  Future<void> _fetchHistoricalMonth(
    String monthKey, {
    bool forceRefresh = false,
  }) async {
    final token = ++_fetchRequestToken;
    isFetchingMonth.value = true;
    monthFetchError.value = null;
    try {
      final mealsFuture = _viewModel.fetchMonthMealsCached(
        monthKey,
        forceRefresh: forceRefresh,
      );
      final expensesFuture = _viewModel.fetchMonthExpensesCached(
        monthKey,
        forceRefresh: forceRefresh,
      );
      final meals = await mealsFuture;
      final expenses = await expensesFuture;
      if (token != _fetchRequestToken || selectedMonth.value != monthKey) {
        return;
      }
      _rebuildFromLists(
        monthKey: monthKey,
        monthMealEntries: meals,
        monthExpenses: expenses,
      );
    } catch (_) {
      if (token != _fetchRequestToken || selectedMonth.value != monthKey) {
        return;
      }
      monthFetchError.value =
          'Unable to load meal history for ${_formatMonth(monthKey)}.';
    } finally {
      if (token == _fetchRequestToken) {
        isFetchingMonth.value = false;
      }
    }
  }

  void _rebuildFromLists({
    required String monthKey,
    required List<MealEntry> monthMealEntries,
    required List<Expense> monthExpenses,
  }) {
    final memberList = _viewModel.members.toList();
    final mealsByDate = <String, Map<String, double>>{};
    double totalMeals = 0.0;

    for (final entry in monthMealEntries) {
      totalMeals += entry.meals;
      final dayMap = mealsByDate.putIfAbsent(
        entry.date,
        () => <String, double>{},
      );
      dayMap[entry.memberId] = (dayMap[entry.memberId] ?? 0.0) + entry.meals;
    }

    final totalMealCost = monthExpenses.fold(0.0, (sum, e) => sum + e.amount);
    final mealRate = totalMeals > 0 ? totalMealCost / totalMeals : 0.0;
    final dates = mealsByDate.keys.toList()..sort();

    final rows = dates.map((date) {
      final dayMeals = mealsByDate[date]!;
      final mealsByMember = <String, double>{
        for (final member in memberList)
          member.id: dayMeals[member.id] ?? 0.0,
      };
      final dailyTotal = dayMeals.values.fold(
        0.0,
        (sum, value) => sum + value,
      );
      return MealHistoryReportRow(
        date: date,
        mealsByMember: mealsByMember,
        dailyTotal: dailyTotal,
        mealRate: mealRate,
        mealCost: dailyTotal * mealRate,
      );
    }).toList();

    reportData.value = MealHistoryReportData(
      monthKey: monthKey,
      monthLabel: _formatMonth(monthKey),
      members: memberList,
      rows: rows,
      summary: MealHistoryReportSummary(
        totalMeals: totalMeals,
        totalMealCost: totalMealCost,
        averageMealRate: mealRate,
        totalActiveDays: dates.length,
      ),
    );
  }

  String _shiftMonth(String yyyyMM, int delta) {
    try {
      final parts = yyyyMM.split('-');
      if (parts.length < 2) return DateFormat('yyyy-MM').format(DateTime.now());
      var year = int.tryParse(parts[0]) ?? DateTime.now().year;
      var month = (int.tryParse(parts[1]) ?? 1) + delta;

      while (month <= 0) {
        month += 12;
        year--;
      }
      while (month > 12) {
        month -= 12;
        year++;
      }

      return '$year-${month.toString().padLeft(2, '0')}';
    } catch (_) {
      return DateFormat('yyyy-MM').format(DateTime.now());
    }
  }

  String _formatMonth(String yyyyMM) {
    try {
      final parts = yyyyMM.split('-');
      if (parts.length < 2) return 'Invalid Month';
      final year = int.tryParse(parts[0]);
      final month = int.tryParse(parts[1]);
      if (year == null || month == null || month < 1 || month > 12) {
        return 'Invalid Month';
      }
      return DateFormat('MMMM yyyy').format(DateTime(year, month));
    } catch (_) {
      return 'Invalid Month';
    }
  }

  @override
  void onClose() {
    for (final worker in _workers) {
      worker.dispose();
    }
    super.onClose();
  }
}
