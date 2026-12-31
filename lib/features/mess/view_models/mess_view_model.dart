import 'dart:async';

import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../../core/localization/khata_formatters.dart';
import '../../../core/localization/locale_controller.dart';
import '../../../core/utils/app_easy_loading.dart';
import '../../../l10n/app_localizations.dart';
import '../../../data/local/hive/hive_constants.dart';
import '../../../data/models/membership_model.dart';
import '../../../data/models/mess_models.dart';
import '../../../data/repositories/deposit_repository.dart';
import '../../../data/repositories/expense_repository.dart';
import '../../../data/repositories/group_member_repository.dart';
import '../../../data/repositories/meal_repository.dart';
import '../../../data/repositories/mess_repository.dart';
import '../../../data/repositories/role_repository.dart';
import '../../auth/view_models/auth_view_model.dart';
import '../meal_history_report/models/meal_history_report_data.dart';

/// Pre-aggregated O(N) monthly snapshot shared by Dashboard, Summary, Payments,
/// Meal Entry, and Meal History so repeated widget builds do O(1) lookups.
class MonthlyCalculationSnapshot {
  final String monthKey;
  final List<MealEntry> monthMeals;
  final List<Expense> monthExpenses;
  final List<Payment> monthPayments;
  final double totalMeals;
  final double totalExpenses;
  final double totalPaid;
  final double mealRate;
  final double remainingBalance;
  final Map<String, double> mealsByMember;
  final Map<String, double> paidByMember;
  final Map<String, double> shoppingByMember;
  final Map<String, double> categoryBreakdown;
  final Map<String, Map<String, double>> dailyMealsByDate;
  final Map<String, double> dailyTotalByDate;

  const MonthlyCalculationSnapshot({
    required this.monthKey,
    required this.monthMeals,
    required this.monthExpenses,
    required this.monthPayments,
    required this.totalMeals,
    required this.totalExpenses,
    required this.totalPaid,
    required this.mealRate,
    required this.remainingBalance,
    required this.mealsByMember,
    required this.paidByMember,
    required this.shoppingByMember,
    required this.categoryBreakdown,
    required this.dailyMealsByDate,
    required this.dailyTotalByDate,
  });
}

class MessViewModel extends GetxController {
  MessViewModel({
    MessRepository? repository,
    GroupMemberRepository? groupMemberRepository,
    MealRepository? mealRepository,
    DepositRepository? depositRepository,
    ExpenseRepository? expenseRepository,
  }) : _repository = repository ?? MessRepository(),
       _groupMemberRepository =
           groupMemberRepository ?? GroupMemberRepository(),
       _mealRepository = mealRepository ?? MealRepository(),
       _depositRepository = depositRepository ?? DepositRepository(),
       _expenseRepository = expenseRepository ?? ExpenseRepository();

  final MessRepository _repository;
  final GroupMemberRepository _groupMemberRepository;
  final MealRepository _mealRepository;
  final DepositRepository _depositRepository;
  final ExpenseRepository _expenseRepository;

  final members = <Member>[].obs;
  final memberships = <MembershipModel>[].obs;
  final mealEntries = <MealEntry>[].obs;
  final expenses = <Expense>[].obs;
  final payments = <Payment>[].obs;
  final categories = <String>[].obs;
  final currencySymbol = '৳'.obs;

  final selectedMonth = ''.obs;

  final isMembersLoading = false.obs;
  final membersError = RxnString();
  final isMealsLoading = false.obs;
  final mealsError = RxnString();
  final isDepositsLoading = false.obs;
  final depositsError = RxnString();
  final isExpensesLoading = false.obs;
  final expensesError = RxnString();

  StreamSubscription<List<MembershipModel>>? _membersSubscription;
  StreamSubscription<List<MealEntry>>? _mealsSubscription;
  StreamSubscription<List<Payment>>? _depositsSubscription;
  StreamSubscription<List<Expense>>? _expensesSubscription;
  Worker? _activeGroupWorker;
  Worker? _activeGroupSettingsWorker;
  Worker? _selectedMonthWorker;
  Worker? _mealsCacheWorker;
  Worker? _expensesCacheWorker;
  Worker? _paymentsCacheWorker;
  String? _boundMembersGroupId;
  String? _boundMealsGroupId;
  String? _boundMealsMonthKey;
  String? _boundDepositsGroupId;
  String? _boundDepositsMonthKey;
  String? _boundExpensesGroupId;
  String? _boundExpensesMonthKey;

  // Memoized O(N) monthly calculation snapshots keyed by monthKey.
  final Map<String, MonthlyCalculationSnapshot> _calcCache =
      <String, MonthlyCalculationSnapshot>{};

  // One-time historical Firestore fetch caches keyed by '$groupId::$monthKey'
  // or '$groupId::$date' to avoid repeated network reads when browsing history.
  final Map<String, List<MealEntry>> _monthMealsCache =
      <String, List<MealEntry>>{};
  final Map<String, List<Expense>> _monthExpensesCache =
      <String, List<Expense>>{};
  final Map<String, List<MealEntry>> _dailyMealsCache =
      <String, List<MealEntry>>{};

  String? get boundMembersGroupId => _boundMembersGroupId;

  String? get activeFirestoreGroupId =>
      _boundDepositsGroupId ??
      _boundMealsGroupId ??
      _boundExpensesGroupId ??
      _boundMembersGroupId ??
      (Get.isRegistered<AuthViewModel>()
          ? Get.find<AuthViewModel>().activeGroup.value?.id
          : null);

  String get pdfCurrencyPrefix {
    final sym = currencySymbol.value.trim();
    if (sym == '৳' || sym.isEmpty) return 'BDT ';
    if (sym == '₹') return 'INR ';
    if (sym == '€') return 'EUR ';
    if (sym == '£') return 'GBP ';
    // Built-in PDF Helvetica supports ASCII cleanly; fallback if non-ASCII.
    final isAscii = sym.codeUnits.every((c) => c >= 32 && c <= 126);
    return isAscii ? sym : '$sym ';
  }

  void clearCaches() {
    _calcCache.clear();
    _monthMealsCache.clear();
    _monthExpensesCache.clear();
    _dailyMealsCache.clear();
  }

  void _invalidateCalcCache() {
    _calcCache.clear();
  }

  bool get isUsingFirestoreMembers =>
      _boundMembersGroupId != null && _groupMemberRepository.isAvailable;

  bool get isUsingFirestoreMeals =>
      _boundMealsGroupId != null && _mealRepository.isAvailable;

  String get activeMealsSource =>
      isUsingFirestoreMeals ? 'Firestore' : 'Hive backup';

  bool get isUsingFirestoreDeposits =>
      _boundDepositsGroupId != null && _depositRepository.isAvailable;

  String get activeDepositsSource =>
      isUsingFirestoreDeposits ? 'Firestore' : 'Hive backup';

  bool get isUsingFirestoreExpenses =>
      _boundExpensesGroupId != null && _expenseRepository.isAvailable;

  String get activeExpensesSource =>
      isUsingFirestoreExpenses ? 'Firestore' : 'Hive backup';

  bool get isFinancialSyncLoading =>
      isMembersLoading.value ||
      isMealsLoading.value ||
      isDepositsLoading.value ||
      isExpensesLoading.value;

  String? get financialSyncError =>
      membersError.value ??
      mealsError.value ??
      depositsError.value ??
      expensesError.value;

  void retryAllFinancialSync() {
    if (membersError.value != null) retryMembersSync();
    if (mealsError.value != null) retryMealSync();
    if (depositsError.value != null) retryDepositsSync();
    if (expensesError.value != null) retryExpensesSync();
  }

  @override
  void onInit() {
    super.onInit();
    _mealsCacheWorker = ever(mealEntries, (_) => _invalidateCalcCache());
    _expensesCacheWorker = ever(expenses, (_) => _invalidateCalcCache());
    _paymentsCacheWorker = ever(payments, (_) => _invalidateCalcCache());
    _load();
    _attachGroupStreams();
    _selectedMonthWorker = ever(selectedMonth, (_) {
      _invalidateCalcCache();
      final authGroupId = Get.isRegistered<AuthViewModel>()
          ? Get.find<AuthViewModel>().activeGroup.value?.id
          : null;
      final groupId =
          authGroupId ??
          _boundMealsGroupId ??
          _boundDepositsGroupId ??
          _boundExpensesGroupId;
      if (groupId != null && groupId.trim().isNotEmpty) {
        bindMealsToGroup(groupId);
        bindDepositsToGroup(groupId);
        bindExpensesToGroup(groupId);
      }
    });
  }

  void _attachGroupStreams() {
    if (!Get.isRegistered<AuthViewModel>()) return;
    final authVm = Get.find<AuthViewModel>();
    _bindAllGroupStreams(authVm.activeGroup.value?.id);
    _syncGroupSettings(authVm.activeGroupSettings.value);
    _activeGroupWorker = ever(authVm.activeGroup, (group) {
      _bindAllGroupStreams(group?.id);
    });
    _activeGroupSettingsWorker = ever(authVm.activeGroupSettings, (settings) {
      _syncGroupSettings(settings);
    });
  }

  void _syncGroupSettings(dynamic settings) {
    if (settings == null) {
      currencySymbol.value = '৳';
      if (!isUsingFirestoreMembers) {
        categories.assignAll(_repository.categories);
      }
      return;
    }
    final List<String> groupCategories = settings.expenseCategories as List<String>;
    if (groupCategories.isNotEmpty) {
      categories.assignAll(groupCategories);
    }
    final String symbol = (settings.currencySymbol as String).trim();
    currencySymbol.value = symbol.isEmpty ? '৳' : symbol;
  }

  void _bindAllGroupStreams(String? groupId) {
    final normalized = groupId?.trim();
    final previousGroup =
        _boundMembersGroupId ??
        _boundMealsGroupId ??
        _boundDepositsGroupId ??
        _boundExpensesGroupId;
    if (previousGroup != normalized) {
      clearCaches();
    }
    bindMembersToGroup(groupId);
    bindMealsToGroup(groupId);
    bindDepositsToGroup(groupId);
    bindExpensesToGroup(groupId);
  }

  void bindMembersToGroup(String? groupId) {
    final normalized = groupId?.trim();
    if (normalized == null ||
        normalized.isEmpty ||
        !_groupMemberRepository.isAvailable) {
      final wasBound = _boundMembersGroupId != null;
      _membersSubscription?.cancel();
      _membersSubscription = null;
      _boundMembersGroupId = null;
      isMembersLoading.value = false;
      membersError.value = null;
      if (wasBound) {
        members.clear();
        memberships.clear();
      }
      return;
    }

    if (_boundMembersGroupId == normalized && _membersSubscription != null) {
      return;
    }

    _membersSubscription?.cancel();
    _boundMembersGroupId = normalized;
    members.clear();
    memberships.clear();
    isMembersLoading.value = true;
    membersError.value = null;

    _membersSubscription = _groupMemberRepository
        .watchGroupMemberships(groupId: normalized)
        .listen(
          (items) {
            if (_boundMembersGroupId != normalized) return;
            memberships.assignAll(items);
            members.assignAll(
              items.map((m) => Member(id: m.userId, name: m.displayName)),
            );
            isMembersLoading.value = false;
            membersError.value = null;
            if (Get.isRegistered<AuthViewModel>()) {
              Get.find<AuthViewModel>().syncActiveGroupMemberCount(items.length);
            }
          },
          onError: (Object error) {
            if (_boundMembersGroupId != normalized) return;
            isMembersLoading.value = false;
            membersError.value = LocaleController.currentL10n.syncErrorMembers;
          },
        );
  }

  void bindMealsToGroup(String? groupId) {
    final normalized = groupId?.trim();
    final monthKey = selectedMonth.value.trim();
    if (normalized == null ||
        normalized.isEmpty ||
        monthKey.isEmpty ||
        !_mealRepository.isAvailable) {
      final wasBound = _boundMealsGroupId != null;
      _mealsSubscription?.cancel();
      _mealsSubscription = null;
      _boundMealsGroupId = null;
      _boundMealsMonthKey = null;
      isMealsLoading.value = false;
      mealsError.value = null;
      if (wasBound) {
        mealEntries.clear();
      }
      return;
    }

    if (_boundMealsGroupId == normalized &&
        _boundMealsMonthKey == monthKey &&
        _mealsSubscription != null) {
      return;
    }

    _mealsSubscription?.cancel();
    _boundMealsGroupId = normalized;
    _boundMealsMonthKey = monthKey;
    final cached = _monthMealsCache['$normalized::$monthKey'];
    if (cached != null) {
      mealEntries.assignAll(cached);
    } else {
      mealEntries.clear();
    }
    isMealsLoading.value = cached == null;
    mealsError.value = null;

    _mealsSubscription = _mealRepository
        .watchMonthMeals(groupId: normalized, monthKey: monthKey)
        .listen(
          (entries) {
            if (_boundMealsGroupId != normalized ||
                _boundMealsMonthKey != monthKey) {
              return;
            }
            final filtered = entries
                .where((e) => e.groupId == null || e.groupId == normalized)
                .toList();
            _monthMealsCache['$normalized::$monthKey'] = filtered;
            mealEntries.assignAll(filtered);
            isMealsLoading.value = false;
            mealsError.value = null;
          },
          onError: (Object error) {
            if (_boundMealsGroupId != normalized ||
                _boundMealsMonthKey != monthKey) {
              return;
            }
            isMealsLoading.value = false;
            mealsError.value = LocaleController.currentL10n.syncErrorMeals;
          },
        );
  }

  void bindDepositsToGroup(String? groupId) {
    final normalized = groupId?.trim();
    final monthKey = selectedMonth.value.trim();
    if (normalized == null ||
        normalized.isEmpty ||
        monthKey.isEmpty ||
        !_depositRepository.isAvailable) {
      final wasBound = _boundDepositsGroupId != null;
      _depositsSubscription?.cancel();
      _depositsSubscription = null;
      _boundDepositsGroupId = null;
      _boundDepositsMonthKey = null;
      isDepositsLoading.value = false;
      depositsError.value = null;
      if (wasBound) {
        payments.clear();
      }
      return;
    }

    if (_boundDepositsGroupId == normalized &&
        _boundDepositsMonthKey == monthKey &&
        _depositsSubscription != null) {
      return;
    }

    _depositsSubscription?.cancel();
    _boundDepositsGroupId = normalized;
    _boundDepositsMonthKey = monthKey;
    payments.clear();
    isDepositsLoading.value = true;
    depositsError.value = null;

    _depositsSubscription = _depositRepository
        .watchMonthDeposits(groupId: normalized, monthKey: monthKey)
        .listen(
          (items) {
            if (_boundDepositsGroupId != normalized ||
                _boundDepositsMonthKey != monthKey) {
              return;
            }
            payments.assignAll(
              items.where((p) => p.groupId == null || p.groupId == normalized),
            );
            isDepositsLoading.value = false;
            depositsError.value = null;
          },
          onError: (Object error) {
            if (_boundDepositsGroupId != normalized ||
                _boundDepositsMonthKey != monthKey) {
              return;
            }
            isDepositsLoading.value = false;
            depositsError.value =
                LocaleController.currentL10n.syncErrorDeposits;
          },
        );
  }

  void bindExpensesToGroup(String? groupId) {
    final normalized = groupId?.trim();
    final monthKey = selectedMonth.value.trim();
    if (normalized == null ||
        normalized.isEmpty ||
        monthKey.isEmpty ||
        !_expenseRepository.isAvailable) {
      final wasBound = _boundExpensesGroupId != null;
      _expensesSubscription?.cancel();
      _expensesSubscription = null;
      _boundExpensesGroupId = null;
      _boundExpensesMonthKey = null;
      isExpensesLoading.value = false;
      expensesError.value = null;
      if (wasBound) {
        expenses.clear();
      }
      return;
    }

    if (_boundExpensesGroupId == normalized &&
        _boundExpensesMonthKey == monthKey &&
        _expensesSubscription != null) {
      return;
    }

    _expensesSubscription?.cancel();
    _boundExpensesGroupId = normalized;
    _boundExpensesMonthKey = monthKey;
    final cached = _monthExpensesCache['$normalized::$monthKey'];
    if (cached != null) {
      expenses.assignAll(cached);
    } else {
      expenses.clear();
    }
    isExpensesLoading.value = cached == null;
    expensesError.value = null;

    _expensesSubscription = _expenseRepository
        .watchMonthExpenses(groupId: normalized, monthKey: monthKey)
        .listen(
          (items) {
            if (_boundExpensesGroupId != normalized ||
                _boundExpensesMonthKey != monthKey) {
              return;
            }
            final filtered = items
                .where((e) => e.groupId == null || e.groupId == normalized)
                .toList();
            _monthExpensesCache['$normalized::$monthKey'] = filtered;
            expenses.assignAll(filtered);
            isExpensesLoading.value = false;
            expensesError.value = null;
          },
          onError: (Object error) {
            if (_boundExpensesGroupId != normalized ||
                _boundExpensesMonthKey != monthKey) {
              return;
            }
            isExpensesLoading.value = false;
            expensesError.value =
                LocaleController.currentL10n.syncErrorExpenses;
          },
        );
  }

  void retryMembersSync() {
    final groupId = _boundMembersGroupId;
    if (groupId == null) return;
    _membersSubscription?.cancel();
    _membersSubscription = null;
    _boundMembersGroupId = null;
    bindMembersToGroup(groupId);
  }

  void retryMealSync() {
    final groupId = _boundMealsGroupId;
    if (groupId == null) return;
    _mealsSubscription?.cancel();
    _mealsSubscription = null;
    _boundMealsGroupId = null;
    bindMealsToGroup(groupId);
  }

  void retryDepositsSync() {
    final groupId = _boundDepositsGroupId;
    if (groupId == null) return;
    _depositsSubscription?.cancel();
    _depositsSubscription = null;
    _boundDepositsGroupId = null;
    bindDepositsToGroup(groupId);
  }

  void retryExpensesSync() {
    final groupId = _boundExpensesGroupId;
    if (groupId == null) return;
    _expensesSubscription?.cancel();
    _expensesSubscription = null;
    _boundExpensesGroupId = null;
    bindExpensesToGroup(groupId);
  }

  void reload() => _load();

  void _load() {
    if (!isUsingFirestoreMembers) {
      members.value = _repository.members;
    }
    if (!isUsingFirestoreMeals) {
      mealEntries.value = _repository.mealEntries;
    }
    if (!isUsingFirestoreExpenses) {
      expenses.value = _repository.expenses;
    }
    if (!isUsingFirestoreDeposits) {
      payments.value = _repository.payments;
    }
    categories.value = _repository.categories;
    selectedMonth.value = DateFormat('yyyy-MM').format(DateTime.now());
  }

  /// One-time cached fetch of meals for [monthKey] (reuses live stream data
  /// when [monthKey] equals [selectedMonth], avoiding extra Firestore reads).
  Future<List<MealEntry>> fetchMonthMealsCached(
    String monthKey, {
    bool forceRefresh = false,
  }) async {
    final trimmedMonth = monthKey.trim();
    if (!isUsingFirestoreMeals || _boundMealsGroupId == null) {
      return mealsForMonth(trimmedMonth);
    }
    if (!forceRefresh && trimmedMonth == selectedMonth.value.trim()) {
      return mealsForMonth(trimmedMonth);
    }
    final cacheKey = '${_boundMealsGroupId!}::$trimmedMonth';
    if (!forceRefresh && _monthMealsCache.containsKey(cacheKey)) {
      return _monthMealsCache[cacheKey]!;
    }
    final fetched = await _mealRepository.fetchMonthMeals(
      groupId: _boundMealsGroupId!,
      monthKey: trimmedMonth,
    );
    final filtered = fetched
        .where((e) => e.groupId == null || e.groupId == _boundMealsGroupId)
        .toList();
    _monthMealsCache[cacheKey] = filtered;
    return filtered;
  }

  /// One-time cached fetch of expenses for [monthKey].
  Future<List<Expense>> fetchMonthExpensesCached(
    String monthKey, {
    bool forceRefresh = false,
  }) async {
    final trimmedMonth = monthKey.trim();
    if (!isUsingFirestoreExpenses || _boundExpensesGroupId == null) {
      return expensesForMonth(trimmedMonth);
    }
    if (!forceRefresh && trimmedMonth == selectedMonth.value.trim()) {
      return expensesForMonth(trimmedMonth);
    }
    final cacheKey = '${_boundExpensesGroupId!}::$trimmedMonth';
    if (!forceRefresh && _monthExpensesCache.containsKey(cacheKey)) {
      return _monthExpensesCache[cacheKey]!;
    }
    final fetched = await _expenseRepository.fetchMonthExpenses(
      groupId: _boundExpensesGroupId!,
      monthKey: trimmedMonth,
    );
    final filtered = fetched
        .where((e) => e.groupId == null || e.groupId == _boundExpensesGroupId)
        .toList();
    _monthExpensesCache[cacheKey] = filtered;
    return filtered;
  }

  /// One-time cached fetch of meals for a single [date] (e.g. Copy Prev on the
  /// 1st of a month crossing into the previous month).
  Future<List<MealEntry>> fetchDailyMealsCached(
    String date, {
    bool forceRefresh = false,
  }) async {
    final trimmedDate = date.trim();
    if (trimmedDate.length < 7) return const <MealEntry>[];
    final monthKey = trimmedDate.substring(0, 7);
    if (!isUsingFirestoreMeals || _boundMealsGroupId == null) {
      return mealEntries.where((e) => e.date == trimmedDate).toList();
    }
    if (!forceRefresh && monthKey == selectedMonth.value.trim()) {
      return mealEntries.where((e) => e.date == trimmedDate).toList();
    }
    final monthCacheKey = '${_boundMealsGroupId!}::$monthKey';
    if (!forceRefresh && _monthMealsCache.containsKey(monthCacheKey)) {
      return _monthMealsCache[monthCacheKey]!
          .where((e) => e.date == trimmedDate)
          .toList();
    }
    final dayCacheKey = '${_boundMealsGroupId!}::$trimmedDate';
    if (!forceRefresh && _dailyMealsCache.containsKey(dayCacheKey)) {
      return _dailyMealsCache[dayCacheKey]!;
    }
    final fetched = await _mealRepository.fetchDailyMeals(
      groupId: _boundMealsGroupId!,
      date: trimmedDate,
    );
    final filtered = fetched
        .where((e) => e.groupId == null || e.groupId == _boundMealsGroupId)
        .toList();
    _dailyMealsCache[dayCacheKey] = filtered;
    return filtered;
  }

  /// Paginated one-time deposit history fetch for Contribution History.
  Future<DepositPage> fetchDepositsPage({
    int limit = 25,
    Object? startAfterCursor,
    String? memberId,
    String? monthKey,
  }) async {
    final groupId = _boundDepositsGroupId ?? activeFirestoreGroupId;
    if (!isUsingFirestoreDeposits || groupId == null || groupId.isEmpty) {
      return const DepositPage(items: <Payment>[], hasMore: false);
    }
    return _depositRepository.fetchDepositsPage(
      groupId: groupId,
      limit: limit,
      startAfterCursor: startAfterCursor,
      memberId: memberId,
      monthKey: monthKey,
    );
  }

  MonthlyCalculationSnapshot snapshotForMonth(String monthKey) {
    // Establish GetX reactive dependency on the underlying lists so Obx
    // rebuilds whenever any financial collection updates.
    mealEntries.length;
    expenses.length;
    payments.length;

    final cached = _calcCache[monthKey];
    if (cached != null) return cached;

    final monthMealsList = <MealEntry>[];
    final mealsByMember = <String, double>{};
    final dailyMealsByDate = <String, Map<String, double>>{};
    final dailyTotalByDate = <String, double>{};
    double totalMealsVal = 0.0;

    for (final entry in mealEntries) {
      if (!entry.date.startsWith(monthKey)) continue;
      monthMealsList.add(entry);
      totalMealsVal += entry.meals;
      mealsByMember[entry.memberId] =
          (mealsByMember[entry.memberId] ?? 0.0) + entry.meals;
      final dayMap = dailyMealsByDate.putIfAbsent(
        entry.date,
        () => <String, double>{},
      );
      dayMap[entry.memberId] = (dayMap[entry.memberId] ?? 0.0) + entry.meals;
      dailyTotalByDate[entry.date] =
          (dailyTotalByDate[entry.date] ?? 0.0) + entry.meals;
    }

    final monthExpensesList = <Expense>[];
    final shoppingByMember = <String, double>{};
    final categoryBreakdown = <String, double>{};
    double totalExpensesVal = 0.0;

    for (final expense in expenses) {
      if (!expense.date.startsWith(monthKey)) continue;
      monthExpensesList.add(expense);
      totalExpensesVal += expense.amount;
      if (expense.memberId.isNotEmpty) {
        shoppingByMember[expense.memberId] =
            (shoppingByMember[expense.memberId] ?? 0.0) + expense.amount;
      }
      categoryBreakdown[expense.category] =
          (categoryBreakdown[expense.category] ?? 0.0) + expense.amount;
    }

    final monthPaymentsList = <Payment>[];
    final paidByMember = <String, double>{};
    double totalPaidVal = 0.0;

    for (final payment in payments) {
      if (payment.month.trim() != monthKey) continue;
      monthPaymentsList.add(payment);
      totalPaidVal += payment.amount;
      paidByMember[payment.memberId] =
          (paidByMember[payment.memberId] ?? 0.0) + payment.amount;
    }

    final rate = totalMealsVal > 0 ? totalExpensesVal / totalMealsVal : 0.0;
    final snapshot = MonthlyCalculationSnapshot(
      monthKey: monthKey,
      monthMeals: monthMealsList,
      monthExpenses: monthExpensesList,
      monthPayments: monthPaymentsList,
      totalMeals: totalMealsVal,
      totalExpenses: totalExpensesVal,
      totalPaid: totalPaidVal,
      mealRate: rate,
      remainingBalance: totalPaidVal - totalExpensesVal,
      mealsByMember: mealsByMember,
      paidByMember: paidByMember,
      shoppingByMember: shoppingByMember,
      categoryBreakdown: categoryBreakdown,
      dailyMealsByDate: dailyMealsByDate,
      dailyTotalByDate: dailyTotalByDate,
    );
    _calcCache[monthKey] = snapshot;
    return snapshot;
  }

  List<MealEntry> get monthMeals => mealsForMonth(selectedMonth.value);

  List<Expense> get monthExpenses => expensesForMonth(selectedMonth.value);

  List<Payment> get monthPayments => paymentsForMonth(selectedMonth.value);

  List<MealEntry> mealsForMonth(String monthKey) =>
      snapshotForMonth(monthKey).monthMeals;

  List<Expense> expensesForMonth(String monthKey) =>
      snapshotForMonth(monthKey).monthExpenses;

  List<Payment> paymentsForMonth(String monthKey) =>
      snapshotForMonth(monthKey).monthPayments;

  double get totalMeals => totalMealsForMonth(selectedMonth.value);

  double get totalExpenses => totalExpensesForMonth(selectedMonth.value);

  double totalMealsForMonth(String monthKey) =>
      snapshotForMonth(monthKey).totalMeals;

  double totalExpensesForMonth(String monthKey) =>
      snapshotForMonth(monthKey).totalExpenses;

  double totalPaidForMonth(String monthKey) =>
      snapshotForMonth(monthKey).totalPaid;

  double mealRateForMonth(String monthKey) =>
      snapshotForMonth(monthKey).mealRate;

  double get mealRate => mealRateForMonth(selectedMonth.value);

  double memberMealsForMonth(String memberId, String monthKey) =>
      snapshotForMonth(monthKey).mealsByMember[memberId] ?? 0.0;

  double memberGrossCostForMonth(String memberId, String monthKey) {
    final snap = snapshotForMonth(monthKey);
    return (snap.mealsByMember[memberId] ?? 0.0) * snap.mealRate;
  }

  double memberPaidForMonth(String memberId, String monthKey) =>
      snapshotForMonth(monthKey).paidByMember[memberId] ?? 0.0;

  double memberBalanceForMonth(String memberId, String monthKey) {
    final snap = snapshotForMonth(monthKey);
    final gross = (snap.mealsByMember[memberId] ?? 0.0) * snap.mealRate;
    final paid = snap.paidByMember[memberId] ?? 0.0;
    return gross - paid;
  }

  double memberShoppingExpensesForMonth(String memberId, String monthKey) =>
      snapshotForMonth(monthKey).shoppingByMember[memberId] ?? 0.0;

  Map<String, double> expenseCategoryBreakdownForMonth(String monthKey) =>
      Map<String, double>.from(snapshotForMonth(monthKey).categoryBreakdown);

  double dailyMealTotalForDate(String date) {
    if (date.length >= 7) {
      final monthKey = date.substring(0, 7);
      return snapshotForMonth(monthKey).dailyTotalByDate[date] ?? 0.0;
    }
    return 0.0;
  }

  double memberMeals(String memberId) =>
      memberMealsForMonth(memberId, selectedMonth.value);

  double memberGrossCost(String memberId) =>
      memberGrossCostForMonth(memberId, selectedMonth.value);

  double memberPaid(String memberId) =>
      memberPaidForMonth(memberId, selectedMonth.value);

  double memberBalance(String memberId) =>
      memberBalanceForMonth(memberId, selectedMonth.value);

  double memberShoppingExpenses(String memberId) =>
      memberShoppingExpensesForMonth(memberId, selectedMonth.value);

  Map<String, double> get monthExpenseCategoryBreakdown =>
      expenseCategoryBreakdownForMonth(selectedMonth.value);

  double get totalPaid => totalPaidForMonth(selectedMonth.value);

  double get remainingBalance => totalPaid - totalExpenses;

  Future<void> addMemberAsync(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw const RoleAuthorizationException(
        code: 'invalid-member',
        message: 'Member name is required.',
      );
    }
    final duplicate = members.any(
      (m) => m.name.trim().toLowerCase() == trimmed.toLowerCase(),
    );
    if (duplicate) {
      throw const RoleAuthorizationException(
        code: 'duplicate-member',
        message: 'A member with this name already exists.',
      );
    }

    if (isUsingFirestoreMembers) {
      final authVm = Get.isRegistered<AuthViewModel>()
          ? Get.find<AuthViewModel>()
          : null;
      await _groupMemberRepository.addMember(
        groupId: _boundMembersGroupId!,
        managerUid: authVm?.currentUser.value?.uid ?? '',
        isAuthorizedManager: authVm?.isManager ?? false,
        name: trimmed,
        sortOrder: members.length,
      );
      return;
    }

    final member = Member(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: trimmed,
    );
    members.add(member);
    _repository.members = members.toList();
  }

  void addMember(String name) {
    unawaited(addMemberAsync(name).catchError((_) {}));
  }

  Future<void> updateMemberAsync(String id, String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw const RoleAuthorizationException(
        code: 'invalid-member',
        message: 'Member name is required.',
      );
    }
    final duplicate = members.any(
      (m) => m.id != id && m.name.trim().toLowerCase() == trimmed.toLowerCase(),
    );
    if (duplicate) {
      throw const RoleAuthorizationException(
        code: 'duplicate-member',
        message: 'Another member already has this name.',
      );
    }

    if (isUsingFirestoreMembers) {
      final authVm = Get.isRegistered<AuthViewModel>()
          ? Get.find<AuthViewModel>()
          : null;
      final existing = members.firstWhereOrNull((m) => m.id == id);
      await _groupMemberRepository.updateMember(
        groupId: _boundMembersGroupId!,
        managerUid: authVm?.currentUser.value?.uid ?? '',
        isAuthorizedManager: authVm?.isManager ?? false,
        memberId: id,
        name: trimmed,
        previousName: existing?.name,
      );
      return;
    }

    final int index = members.indexWhere((m) => m.id == id);
    if (index == -1) return;
    members[index] = members[index].copyWith(name: trimmed);
    members.refresh();
    _repository.members = members.toList();
  }

  void updateMember(String id, String name) {
    unawaited(updateMemberAsync(id, name).catchError((_) {}));
  }

  Future<void> deleteMemberAsync(String id) async {
    if (isUsingFirestoreMembers) {
      final authVm = Get.isRegistered<AuthViewModel>()
          ? Get.find<AuthViewModel>()
          : null;
      await _groupMemberRepository.deleteMember(
        groupId: _boundMembersGroupId!,
        managerUid: authVm?.currentUser.value?.uid ?? '',
        isAuthorizedManager: authVm?.isManager ?? false,
        memberId: id,
      );
      return;
    }

    members.removeWhere((m) => m.id == id);
    _repository.members = members.toList();
    if (!isUsingFirestoreDeposits) {
      payments.removeWhere((p) => p.memberId == id);
      _repository.payments = payments.toList();
    }
    if (!isUsingFirestoreMeals) {
      mealEntries.removeWhere((e) => e.memberId == id);
      _repository.mealEntries = mealEntries.toList();
    }
  }

  void deleteMember(String id) {
    unawaited(deleteMemberAsync(id).catchError((_) {}));
  }

  Future<void> reorderMembersAsync(int oldIndex, int newIndex) async {
    final list = members.toList();
    if (oldIndex == newIndex ||
        oldIndex < 0 ||
        oldIndex >= list.length ||
        newIndex < 0 ||
        newIndex >= list.length) {
      return;
    }
    final existingSortOrders = <String, int>{
      for (final m in memberships) m.userId: m.sortOrder,
    };
    list.insert(newIndex, list.removeAt(oldIndex));
    members.value = list;
    if (isUsingFirestoreMembers) {
      final authVm = Get.isRegistered<AuthViewModel>()
          ? Get.find<AuthViewModel>()
          : null;
      await _groupMemberRepository.reorderMembers(
        groupId: _boundMembersGroupId!,
        managerUid: authVm?.currentUser.value?.uid ?? '',
        isAuthorizedManager: authVm?.isManager ?? false,
        orderedMemberIds: list.map((m) => m.id).toList(),
        existingSortOrders: existingSortOrders.isEmpty
            ? null
            : existingSortOrders,
      );
      return;
    }
    _repository.members = list;
  }

  void reorderMembers(int oldIndex, int newIndex) {
    unawaited(reorderMembersAsync(oldIndex, newIndex).catchError((_) {}));
  }

  /// Returns `true` if any meal changes were written, `false` if already up to date.
  Future<bool> saveDayMealsAsync(
    String date,
    Map<String, double> mealsMap,
  ) async {
    if (isUsingFirestoreMeals) {
      final authVm = Get.isRegistered<AuthViewModel>()
          ? Get.find<AuthViewModel>()
          : null;
      final existingDayMeals = mealEntries
          .where((entry) => entry.date == date)
          .toList();
      final changed = await _mealRepository.saveDayMeals(
        groupId: _boundMealsGroupId!,
        recordedByUid: authVm?.currentUser.value?.uid ?? '',
        isAuthorizedManager: authVm?.isManager ?? false,
        date: date,
        mealsMap: mealsMap,
        existingDayMeals: existingDayMeals,
      );
      if (changed) {
        _dailyMealsCache.remove('${_boundMealsGroupId!}::$date');
      }
      return changed;
    }

    mealEntries.removeWhere((e) => e.date == date);
    for (final entry in mealsMap.entries) {
      final count = MealRepository.normalizeMeals(entry.value);
      if (count > 0) {
        mealEntries.add(
          MealEntry(memberId: entry.key, date: date, meals: count),
        );
      }
    }
    _repository.mealEntries = mealEntries.toList();
    return true;
  }

  void saveDayMeals(String date, Map<String, double> mealsMap) {
    unawaited(saveDayMealsAsync(date, mealsMap).catchError((_) => false));
  }

  Future<void> upsertMeal(MealEntry entry) async {
    if (isUsingFirestoreMeals) {
      final authVm = Get.isRegistered<AuthViewModel>()
          ? Get.find<AuthViewModel>()
          : null;
      await _mealRepository.upsertMeal(
        groupId: _boundMealsGroupId!,
        recordedByUid: authVm?.currentUser.value?.uid ?? '',
        isAuthorizedManager: authVm?.isManager ?? false,
        entry: entry,
      );
      _dailyMealsCache.remove('${_boundMealsGroupId!}::${entry.date}');
      if (entry.monthKey != selectedMonth.value) {
        _monthMealsCache.remove('${_boundMealsGroupId!}::${entry.monthKey}');
      }
      return;
    }

    mealEntries.removeWhere(
      (e) => e.date == entry.date && e.memberId == entry.memberId,
    );
    final normalized = MealRepository.normalizeMeals(entry.meals);
    if (normalized > 0) {
      mealEntries.add(entry.copyWith(meals: normalized));
    }
    _repository.mealEntries = mealEntries.toList();
  }

  Future<void> deleteMeal({
    required String date,
    required String memberId,
  }) async {
    if (isUsingFirestoreMeals) {
      final authVm = Get.isRegistered<AuthViewModel>()
          ? Get.find<AuthViewModel>()
          : null;
      await _mealRepository.deleteMeal(
        groupId: _boundMealsGroupId!,
        recordedByUid: authVm?.currentUser.value?.uid ?? '',
        isAuthorizedManager: authVm?.isManager ?? false,
        date: date,
        memberId: memberId,
      );
      _dailyMealsCache.remove('${_boundMealsGroupId!}::$date');
      if (date.length >= 7 && date.substring(0, 7) != selectedMonth.value) {
        _monthMealsCache.remove(
          '${_boundMealsGroupId!}::${date.substring(0, 7)}',
        );
      }
      return;
    }

    mealEntries.removeWhere((e) => e.date == date && e.memberId == memberId);
    _repository.mealEntries = mealEntries.toList();
  }

  List<MealEntry> memberMealHistory(String memberId, {String? monthKey}) {
    return mealEntries
        .where(
          (entry) =>
              entry.memberId == memberId &&
              (monthKey == null || entry.date.startsWith(monthKey)),
        )
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  @override
  void onClose() {
    _membersSubscription?.cancel();
    _mealsSubscription?.cancel();
    _depositsSubscription?.cancel();
    _expensesSubscription?.cancel();
    _activeGroupWorker?.dispose();
    _activeGroupSettingsWorker?.dispose();
    _selectedMonthWorker?.dispose();
    _mealsCacheWorker?.dispose();
    _expensesCacheWorker?.dispose();
    _paymentsCacheWorker?.dispose();
    clearCaches();
    super.onClose();
  }

  double getMeal(String memberId, String date) {
    if (date.length >= 7) {
      final monthKey = date.substring(0, 7);
      return snapshotForMonth(monthKey).dailyMealsByDate[date]?[memberId] ??
          0.0;
    }
    return 0.0;
  }

  Map<String, double> getDayMeals(String date) {
    final dayMap = date.length >= 7
        ? snapshotForMonth(date.substring(0, 7)).dailyMealsByDate[date]
        : null;
    final map = <String, double>{};
    for (final member in members) {
      map[member.id] = dayMap?[member.id] ?? 0.0;
    }
    return map;
  }

  Future<void> addExpenseAsync(Expense expense) async {
    if (isUsingFirestoreExpenses) {
      final authVm = Get.isRegistered<AuthViewModel>()
          ? Get.find<AuthViewModel>()
          : null;
      await _expenseRepository.addExpense(
        groupId: _boundExpensesGroupId!,
        recordedByUid: authVm?.currentUser.value?.uid ?? '',
        isAuthorizedManager: authVm?.isManager ?? false,
        expense: expense,
      );
      if (expense.monthKey != selectedMonth.value) {
        _monthExpensesCache.remove(
          '${_boundExpensesGroupId!}::${expense.monthKey}',
        );
      }
      return;
    }

    final normalized = expense.copyWith(
      amount: ExpenseRepository.normalizeAmount(expense.amount),
    );
    expenses.add(normalized);
    _repository.expenses = expenses.toList();
  }

  void addExpense(Expense expense) {
    unawaited(addExpenseAsync(expense).catchError((_) {}));
  }

  Future<void> updateExpenseAsync(Expense updated) async {
    if (isUsingFirestoreExpenses) {
      final authVm = Get.isRegistered<AuthViewModel>()
          ? Get.find<AuthViewModel>()
          : null;
      final existing = expenses.firstWhereOrNull((e) => e.id == updated.id);
      await _expenseRepository.updateExpense(
        groupId: _boundExpensesGroupId!,
        recordedByUid: authVm?.currentUser.value?.uid ?? '',
        isAuthorizedManager: authVm?.isManager ?? false,
        updated: updated,
        existing: existing,
      );
      if (updated.monthKey != selectedMonth.value) {
        _monthExpensesCache.remove(
          '${_boundExpensesGroupId!}::${updated.monthKey}',
        );
      }
      return;
    }

    final int index = expenses.indexWhere((e) => e.id == updated.id);
    if (index == -1) return;
    expenses[index] = updated.copyWith(
      amount: ExpenseRepository.normalizeAmount(updated.amount),
    );
    expenses.refresh();
    _repository.expenses = expenses.toList();
  }

  void updateExpense(Expense updated) {
    unawaited(updateExpenseAsync(updated).catchError((_) {}));
  }

  Future<void> deleteExpenseAsync(String id) async {
    if (isUsingFirestoreExpenses) {
      final authVm = Get.isRegistered<AuthViewModel>()
          ? Get.find<AuthViewModel>()
          : null;
      await _expenseRepository.deleteExpense(
        groupId: _boundExpensesGroupId!,
        recordedByUid: authVm?.currentUser.value?.uid ?? '',
        isAuthorizedManager: authVm?.isManager ?? false,
        expenseId: id,
      );
      return;
    }

    expenses.removeWhere((e) => e.id == id);
    _repository.expenses = expenses.toList();
  }

  void deleteExpense(String id) {
    unawaited(deleteExpenseAsync(id).catchError((_) {}));
  }

  Future<void> addPaymentAsync(Payment payment) async {
    if (isUsingFirestoreDeposits) {
      final authVm = Get.isRegistered<AuthViewModel>()
          ? Get.find<AuthViewModel>()
          : null;
      await _depositRepository.addDeposit(
        groupId: _boundDepositsGroupId!,
        recordedByUid: authVm?.currentUser.value?.uid ?? '',
        isAuthorizedManager: authVm?.isManager ?? false,
        payment: payment,
      );
      return;
    }

    final normalized = payment.copyWith(
      amount: DepositRepository.normalizeAmount(payment.amount),
    );
    payments.add(normalized);
    _repository.payments = payments.toList();
  }

  void addPayment(Payment payment) {
    unawaited(addPaymentAsync(payment).catchError((_) {}));
  }

  Future<void> updatePaymentAsync(Payment updated) async {
    if (isUsingFirestoreDeposits) {
      final authVm = Get.isRegistered<AuthViewModel>()
          ? Get.find<AuthViewModel>()
          : null;
      final existing = payments.firstWhereOrNull((p) => p.id == updated.id);
      await _depositRepository.updateDeposit(
        groupId: _boundDepositsGroupId!,
        recordedByUid: authVm?.currentUser.value?.uid ?? '',
        isAuthorizedManager: authVm?.isManager ?? false,
        updated: updated,
        existing: existing,
      );
      return;
    }

    final int index = payments.indexWhere((p) => p.id == updated.id);
    if (index == -1) return;
    payments[index] = updated.copyWith(
      amount: DepositRepository.normalizeAmount(updated.amount),
    );
    payments.refresh();
    _repository.payments = payments.toList();
  }

  void updatePayment(Payment updated) {
    unawaited(updatePaymentAsync(updated).catchError((_) {}));
  }

  Future<void> deletePaymentAsync(String id) async {
    if (isUsingFirestoreDeposits) {
      final authVm = Get.isRegistered<AuthViewModel>()
          ? Get.find<AuthViewModel>()
          : null;
      await _depositRepository.deleteDeposit(
        groupId: _boundDepositsGroupId!,
        recordedByUid: authVm?.currentUser.value?.uid ?? '',
        isAuthorizedManager: authVm?.isManager ?? false,
        depositId: id,
      );
      return;
    }

    payments.removeWhere((p) => p.id == id);
    _repository.payments = payments.toList();
  }

  void deletePayment(String id) {
    unawaited(deletePaymentAsync(id).catchError((_) {}));
  }

  List<Payment> memberMonthPayments(String memberId) =>
      monthPayments.where((p) => p.memberId == memberId).toList();

  List<Payment> paymentsForDate(String dateKey) =>
      payments.where((p) => p.dateKey == dateKey).toList();

  List<Payment> memberDepositHistory(String memberId, {String? monthKey}) {
    return payments
        .where(
          (p) =>
              p.memberId == memberId &&
              (monthKey == null || p.month == monthKey),
        )
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  Future<bool> addCategoryAsync(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw const RoleAuthorizationException(
        code: 'invalid-category',
        message: 'Category name is required.',
      );
    }
    final duplicate = categories.any(
      (c) => c.trim().toLowerCase() == trimmed.toLowerCase(),
    );
    if (duplicate) {
      throw const RoleAuthorizationException(
        code: 'duplicate-category',
        message: 'This category already exists.',
      );
    }

    final next = <String>[...categories, trimmed];
    final authVm = Get.isRegistered<AuthViewModel>()
        ? Get.find<AuthViewModel>()
        : null;
    if (authVm != null && authVm.hasActiveGroup) {
      await authVm.updateActiveGroupCategories(next);
      categories.assignAll(next);
      return true;
    }

    categories.assignAll(next);
    _repository.categories = next;
    return true;
  }

  void addCategory(String name) {
    unawaited(addCategoryAsync(name).catchError((_) => false));
  }

  Future<bool> deleteCategoryAsync(int index) async {
    if (index < 0 || index >= categories.length) return false;
    if (categories.length <= 1) {
      throw const RoleAuthorizationException(
        code: 'last-category',
        message: 'At least one expense category is required.',
      );
    }

    final next = List<String>.from(categories)..removeAt(index);
    final authVm = Get.isRegistered<AuthViewModel>()
        ? Get.find<AuthViewModel>()
        : null;
    if (authVm != null && authVm.hasActiveGroup) {
      await authVm.updateActiveGroupCategories(next);
      categories.assignAll(next);
      return true;
    }

    categories.assignAll(next);
    _repository.categories = next;
    return true;
  }

  void deleteCategory(int index) {
    unawaited(deleteCategoryAsync(index).catchError((_) => false));
  }

  void setMonth(String yyyyMM) {
    selectedMonth.value = yyyyMM;
  }

  void prevMonth() {
    try {
      final parts = selectedMonth.value.split('-');
      if (parts.length < 2) return;
      var year = int.tryParse(parts[0]) ?? DateTime.now().year;
      var month = (int.tryParse(parts[1]) ?? 1) - 1;
      if (month == 0) {
        month = 12;
        year--;
      }
      selectedMonth.value = '$year-${month.toString().padLeft(2, '0')}';
    } catch (_) {
      selectedMonth.value = DateFormat('yyyy-MM').format(DateTime.now());
    }
  }

  void nextMonth() {
    try {
      final parts = selectedMonth.value.split('-');
      if (parts.length < 2) return;
      var year = int.tryParse(parts[0]) ?? DateTime.now().year;
      var month = (int.tryParse(parts[1]) ?? 1) + 1;
      if (month == 13) {
        month = 1;
        year++;
      }
      selectedMonth.value = '$year-${month.toString().padLeft(2, '0')}';
    } catch (_) {
      selectedMonth.value = DateFormat('yyyy-MM').format(DateTime.now());
    }
  }

  String get monthLabel => KhataFormatters.formatMonthKey(
    selectedMonth.value,
    LocaleController.currentLocale,
    LocaleController.currentL10n,
  );

  void wipeAllData() {
    members.clear();
    mealEntries.clear();
    expenses.clear();
    payments.clear();
    categories.value = HiveConstants.defaultCategories.toList();
    _repository.members = [];
    _repository.mealEntries = [];
    _repository.expenses = [];
    _repository.payments = [];
    _repository.categories = HiveConstants.defaultCategories.toList();
    _repository.notes = [];
    _repository.bazaarSchedule = [];
    _repository.shoppingList = [];
  }

  String _pdfMonthLabel(String monthKey) {
    return KhataFormatters.formatMonthKey(
      monthKey,
      LocaleController.englishLocale,
      lookupAppLocalizations(LocaleController.englishLocale),
    );
  }

  Future<void> generatePdf() async {
    final monthKey = selectedMonth.value;
    final memberList = members.toList();
    final monthExpensesList = expensesForMonth(monthKey);
    if (memberList.isEmpty && monthExpensesList.isEmpty) {
      unawaited(
        AppEasyLoading.showInfo(
          LocaleController.currentL10n.noDataToExportMonth(monthLabel),
        ),
      );
      return;
    }

    final snap = snapshotForMonth(monthKey);
    final rate = snap.mealRate;
    final totalMealsValue = snap.totalMeals;
    final totalExpensesValue = snap.totalExpenses;
    final currency = pdfCurrencyPrefix;
    final pdfMonth = _pdfMonthLabel(monthKey);
    final groupName = Get.isRegistered<AuthViewModel>()
        ? (Get.find<AuthViewModel>().activeGroup.value?.name ?? '')
        : '';

    try {
      final pdf = pw.Document();
      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(32),
          header: (_) => pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                groupName.isNotEmpty
                    ? '$groupName — Monthly Report'
                    : 'Mess Manager Report',
                style: pw.TextStyle(
                  fontSize: 20,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Text(
                'Month: $pdfMonth',
                style: const pw.TextStyle(
                  fontSize: 12,
                  color: PdfColors.grey700,
                ),
              ),
              pw.SizedBox(height: 6),
              pw.Divider(),
            ],
          ),
          build: (_) => [
            pw.Text(
              'Summary',
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 4),
            pw.TableHelper.fromTextArray(
              headers: ['Metric', 'Value'],
              data: [
                ['Total Meals', totalMealsValue.toStringAsFixed(2)],
                [
                  'Total Expenses',
                  '$currency${totalExpensesValue.toStringAsFixed(2)}',
                ],
                ['Total Collected', '$currency${snap.totalPaid.toStringAsFixed(2)}'],
                ['Meal Rate', '$currency${rate.toStringAsFixed(4)} / meal'],
              ],
            ),
            pw.SizedBox(height: 14),
            pw.Text(
              'Member Summary',
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 4),
            pw.TableHelper.fromTextArray(
              headers: ['Member', 'Meals', 'Gross Cost', 'Paid', 'Balance'],
              data: memberList.map((member) {
                final meals = memberMealsForMonth(member.id, monthKey);
                final gross = memberGrossCostForMonth(member.id, monthKey);
                final paid = memberPaidForMonth(member.id, monthKey);
                final balance = memberBalanceForMonth(member.id, monthKey);
                return [
                  member.name,
                  meals.toStringAsFixed(2),
                  gross.toStringAsFixed(2),
                  paid.toStringAsFixed(2),
                  '${balance >= 0 ? 'Due: ' : 'Adv: '}${balance.abs().toStringAsFixed(2)}',
                ];
              }).toList(),
            ),
            pw.SizedBox(height: 14),
            pw.Text(
              'Expense Details',
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 4),
            pw.TableHelper.fromTextArray(
              headers: ['Date', 'Category', 'Amount', 'Note'],
              data: monthExpensesList
                  .map(
                    (expense) => [
                      expense.date,
                      expense.category,
                      expense.amount.toStringAsFixed(2),
                      expense.note,
                    ],
                  )
                  .toList(),
            ),
          ],
        ),
      );
      await Printing.layoutPdf(onLayout: (_) async => pdf.save());
    } catch (_) {
      unawaited(
        AppEasyLoading.showError(
          LocaleController.currentL10n.unableToExportPdf,
        ),
      );
    }
  }

  Future<void> exportMealHistoryReportPdf(
    MealHistoryReportData reportData, {
    required bool share,
  }) async {
    if (reportData.rows.isEmpty) {
      unawaited(
        AppEasyLoading.showInfo(
          LocaleController.currentL10n.noMealRecordsToExportMonth(
            reportData.monthLabel,
          ),
        ),
      );
      return;
    }

    final currency = pdfCurrencyPrefix;
    final pdfMonth = _pdfMonthLabel(reportData.monthKey);
    final groupName = Get.isRegistered<AuthViewModel>()
        ? (Get.find<AuthViewModel>().activeGroup.value?.name ?? '')
        : '';

    try {
      final pdf = pw.Document();

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4.landscape,
          margin: const pw.EdgeInsets.all(24),
          header: (_) => pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                groupName.isNotEmpty
                    ? '$groupName — Meal History Report'
                    : 'Meal History Report',
                style: pw.TextStyle(
                  fontSize: 20,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Text(
                'Month: $pdfMonth',
                style: const pw.TextStyle(
                  fontSize: 12,
                  color: PdfColors.grey700,
                ),
              ),
              pw.SizedBox(height: 6),
              pw.Divider(),
            ],
          ),
          build: (_) => [
            pw.TableHelper.fromTextArray(
              headers: reportData.headers,
              data: reportData.tableData,
              headerStyle: pw.TextStyle(
                color: PdfColors.white,
                fontWeight: pw.FontWeight.bold,
                fontSize: 8.5,
              ),
              cellStyle: const pw.TextStyle(fontSize: 8),
              headerDecoration: const pw.BoxDecoration(
                color: PdfColors.green700,
              ),
              cellAlignment: pw.Alignment.center,
              cellAlignments: const {0: pw.Alignment.centerLeft},
              border: pw.TableBorder.all(color: PdfColors.grey300),
            ),
            pw.SizedBox(height: 12),
            pw.Text(
              'Monthly Summary',
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 4),
            pw.TableHelper.fromTextArray(
              headers: const ['Metric', 'Value'],
              data: [
                [
                  'Total meals',
                  reportData.summary.totalMeals.toStringAsFixed(2),
                ],
                [
                  'Total meal cost',
                  '$currency${reportData.summary.totalMealCost.toStringAsFixed(2)}',
                ],
                [
                  'Average meal rate',
                  '$currency${reportData.summary.averageMealRate.toStringAsFixed(4)}',
                ],
                [
                  'Total active days',
                  reportData.summary.totalActiveDays.toString(),
                ],
              ],
              headerStyle: pw.TextStyle(
                color: PdfColors.white,
                fontWeight: pw.FontWeight.bold,
              ),
              headerDecoration: const pw.BoxDecoration(
                color: PdfColors.green700,
              ),
              border: pw.TableBorder.all(color: PdfColors.grey300),
            ),
          ],
        ),
      );

      final bytes = await pdf.save();
      if (share) {
        await Printing.sharePdf(
          bytes: bytes,
          filename: 'meal_history_${reportData.monthKey}.pdf',
        );
      } else {
        await Printing.layoutPdf(onLayout: (_) async => bytes);
      }
    } catch (_) {
      unawaited(
        AppEasyLoading.showError(
          LocaleController.currentL10n.unableToExportPdf,
        ),
      );
    }
  }
}
