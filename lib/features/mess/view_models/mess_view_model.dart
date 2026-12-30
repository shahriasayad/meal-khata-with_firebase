import 'dart:async';

import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../../data/local/hive/hive_constants.dart';
import '../../../data/models/mess_models.dart';
import '../../../data/repositories/deposit_repository.dart';
import '../../../data/repositories/expense_repository.dart';
import '../../../data/repositories/group_member_repository.dart';
import '../../../data/repositories/meal_repository.dart';
import '../../../data/repositories/mess_repository.dart';
import '../../auth/view_models/auth_view_model.dart';
import '../meal_history_report/models/meal_history_report_data.dart';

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
  final mealEntries = <MealEntry>[].obs;
  final expenses = <Expense>[].obs;
  final payments = <Payment>[].obs;
  final categories = <String>[].obs;
  final bazaarSchedule = <BazaarScheduleEntry>[].obs;
  final shoppingList = <ShoppingItem>[].obs;

  final selectedMonth = ''.obs;
  final currentTabIndex = 0.obs;

  final isMembersLoading = false.obs;
  final membersError = RxnString();
  final isMealsLoading = false.obs;
  final mealsError = RxnString();
  final isDepositsLoading = false.obs;
  final depositsError = RxnString();
  final isExpensesLoading = false.obs;
  final expensesError = RxnString();

  StreamSubscription<List<Member>>? _membersSubscription;
  StreamSubscription<List<MealEntry>>? _mealsSubscription;
  StreamSubscription<List<Payment>>? _depositsSubscription;
  StreamSubscription<List<Expense>>? _expensesSubscription;
  Worker? _activeGroupWorker;
  Worker? _activeGroupSettingsWorker;
  String? _boundMembersGroupId;
  String? _boundMealsGroupId;
  String? _boundDepositsGroupId;
  String? _boundExpensesGroupId;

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
    _load();
    _attachGroupStreams();
  }

  void _attachGroupStreams() {
    if (!Get.isRegistered<AuthViewModel>()) return;
    final authVm = Get.find<AuthViewModel>();
    _bindAllGroupStreams(authVm.activeGroup.value?.id);
    _syncGroupSettingsCategories(authVm.activeGroupSettings.value?.expenseCategories);
    _activeGroupWorker = ever(authVm.activeGroup, (group) {
      _bindAllGroupStreams(group?.id);
    });
    _activeGroupSettingsWorker = ever(authVm.activeGroupSettings, (settings) {
      _syncGroupSettingsCategories(settings?.expenseCategories);
    });
  }

  void _syncGroupSettingsCategories(List<String>? groupCategories) {
    if (groupCategories != null && groupCategories.isNotEmpty) {
      categories.assignAll(groupCategories);
    }
  }

  void _bindAllGroupStreams(String? groupId) {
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
      }
      return;
    }

    if (_boundMembersGroupId == normalized && _membersSubscription != null) {
      return;
    }

    _membersSubscription?.cancel();
    _boundMembersGroupId = normalized;
    members.clear();
    isMembersLoading.value = true;
    membersError.value = null;

    _membersSubscription = _groupMemberRepository
        .watchGroupMembers(groupId: normalized)
        .listen(
          (items) {
            if (_boundMembersGroupId != normalized) return;
            members.assignAll(items);
            isMembersLoading.value = false;
            membersError.value = null;
          },
          onError: (Object error) {
            if (_boundMembersGroupId != normalized) return;
            isMembersLoading.value = false;
            membersError.value = 'Unable to sync members from Firestore.';
          },
        );
  }

  void bindMealsToGroup(String? groupId) {
    final normalized = groupId?.trim();
    if (normalized == null ||
        normalized.isEmpty ||
        !_mealRepository.isAvailable) {
      final wasBound = _boundMealsGroupId != null;
      _mealsSubscription?.cancel();
      _mealsSubscription = null;
      _boundMealsGroupId = null;
      isMealsLoading.value = false;
      mealsError.value = null;
      if (wasBound) {
        mealEntries.clear();
      }
      return;
    }

    if (_boundMealsGroupId == normalized && _mealsSubscription != null) {
      return;
    }

    _mealsSubscription?.cancel();
    _boundMealsGroupId = normalized;
    mealEntries.clear();
    isMealsLoading.value = true;
    mealsError.value = null;

    _mealsSubscription = _mealRepository
        .watchGroupMeals(groupId: normalized)
        .listen(
          (entries) {
            if (_boundMealsGroupId != normalized) return;
            mealEntries.assignAll(
              entries.where((e) => e.groupId == null || e.groupId == normalized),
            );
            isMealsLoading.value = false;
            mealsError.value = null;
          },
          onError: (Object error) {
            if (_boundMealsGroupId != normalized) return;
            isMealsLoading.value = false;
            mealsError.value = 'Unable to sync meals from Firestore.';
          },
        );
  }

  void bindDepositsToGroup(String? groupId) {
    final normalized = groupId?.trim();
    if (normalized == null ||
        normalized.isEmpty ||
        !_depositRepository.isAvailable) {
      final wasBound = _boundDepositsGroupId != null;
      _depositsSubscription?.cancel();
      _depositsSubscription = null;
      _boundDepositsGroupId = null;
      isDepositsLoading.value = false;
      depositsError.value = null;
      if (wasBound) {
        payments.clear();
      }
      return;
    }

    if (_boundDepositsGroupId == normalized && _depositsSubscription != null) {
      return;
    }

    _depositsSubscription?.cancel();
    _boundDepositsGroupId = normalized;
    payments.clear();
    isDepositsLoading.value = true;
    depositsError.value = null;

    _depositsSubscription = _depositRepository
        .watchGroupDeposits(groupId: normalized)
        .listen(
          (items) {
            if (_boundDepositsGroupId != normalized) return;
            payments.assignAll(
              items.where((p) => p.groupId == null || p.groupId == normalized),
            );
            isDepositsLoading.value = false;
            depositsError.value = null;
          },
          onError: (Object error) {
            if (_boundDepositsGroupId != normalized) return;
            isDepositsLoading.value = false;
            depositsError.value = 'Unable to sync deposits from Firestore.';
          },
        );
  }

  void bindExpensesToGroup(String? groupId) {
    final normalized = groupId?.trim();
    if (normalized == null ||
        normalized.isEmpty ||
        !_expenseRepository.isAvailable) {
      final wasBound = _boundExpensesGroupId != null;
      _expensesSubscription?.cancel();
      _expensesSubscription = null;
      _boundExpensesGroupId = null;
      isExpensesLoading.value = false;
      expensesError.value = null;
      if (wasBound) {
        expenses.clear();
      }
      return;
    }

    if (_boundExpensesGroupId == normalized && _expensesSubscription != null) {
      return;
    }

    _expensesSubscription?.cancel();
    _boundExpensesGroupId = normalized;
    expenses.clear();
    isExpensesLoading.value = true;
    expensesError.value = null;

    _expensesSubscription = _expenseRepository
        .watchGroupExpenses(groupId: normalized)
        .listen(
          (items) {
            if (_boundExpensesGroupId != normalized) return;
            expenses.assignAll(
              items.where((e) => e.groupId == null || e.groupId == normalized),
            );
            isExpensesLoading.value = false;
            expensesError.value = null;
          },
          onError: (Object error) {
            if (_boundExpensesGroupId != normalized) return;
            isExpensesLoading.value = false;
            expensesError.value = 'Unable to sync expenses from Firestore.';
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
    bazaarSchedule.value = _repository.bazaarSchedule;
    shoppingList.value = _repository.shoppingList;
    selectedMonth.value = DateFormat('yyyy-MM').format(DateTime.now());
  }

  List<MealEntry> get monthMeals => mealsForMonth(selectedMonth.value);

  List<Expense> get monthExpenses => expensesForMonth(selectedMonth.value);

  List<Payment> get monthPayments => paymentsForMonth(selectedMonth.value);

  List<MealEntry> mealsForMonth(String monthKey) =>
      mealEntries.where((entry) => entry.date.startsWith(monthKey)).toList();

  List<Expense> expensesForMonth(String monthKey) =>
      expenses.where((expense) => expense.date.startsWith(monthKey)).toList();

  List<Payment> paymentsForMonth(String monthKey) =>
      payments.where((payment) => payment.month.trim() == monthKey).toList();

  double get totalMeals => totalMealsForMonth(selectedMonth.value);

  double get totalExpenses => totalExpensesForMonth(selectedMonth.value);

  double totalMealsForMonth(String monthKey) =>
      mealsForMonth(monthKey).fold(0.0, (sum, entry) => sum + entry.meals);

  double totalExpensesForMonth(String monthKey) => expensesForMonth(
    monthKey,
  ).fold(0.0, (sum, expense) => sum + expense.amount);

  double totalPaidForMonth(String monthKey) =>
      paymentsForMonth(monthKey).fold(0.0, (sum, p) => sum + p.amount);

  double mealRateForMonth(String monthKey) {
    final totalMealsValue = totalMealsForMonth(monthKey);
    return totalMealsValue > 0
        ? totalExpensesForMonth(monthKey) / totalMealsValue
        : 0.0;
  }

  double get mealRate => mealRateForMonth(selectedMonth.value);

  double memberMealsForMonth(String memberId, String monthKey) =>
      mealsForMonth(monthKey)
          .where((e) => e.memberId == memberId)
          .fold(0.0, (sum, e) => sum + e.meals);

  double memberGrossCostForMonth(String memberId, String monthKey) =>
      memberMealsForMonth(memberId, monthKey) * mealRateForMonth(monthKey);

  double memberPaidForMonth(String memberId, String monthKey) =>
      paymentsForMonth(monthKey)
          .where((p) => p.memberId == memberId)
          .fold(0.0, (sum, p) => sum + p.amount);

  double memberBalanceForMonth(String memberId, String monthKey) =>
      memberGrossCostForMonth(memberId, monthKey) -
      memberPaidForMonth(memberId, monthKey);

  double memberShoppingExpensesForMonth(String memberId, String monthKey) =>
      expensesForMonth(monthKey)
          .where((e) => e.memberId == memberId)
          .fold(0.0, (sum, e) => sum + e.amount);

  Map<String, double> expenseCategoryBreakdownForMonth(String monthKey) {
    final map = <String, double>{};
    for (final expense in expensesForMonth(monthKey)) {
      map[expense.category] = (map[expense.category] ?? 0) + expense.amount;
    }
    return map;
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

  void addMember(String name) {
    if (isUsingFirestoreMembers) {
      final authVm = Get.isRegistered<AuthViewModel>()
          ? Get.find<AuthViewModel>()
          : null;
      unawaited(
        _groupMemberRepository.addMember(
          groupId: _boundMembersGroupId!,
          managerUid: authVm?.currentUser.value?.uid ?? '',
          isAuthorizedManager: authVm?.isManager ?? false,
          name: name,
          sortOrder: members.length,
        ),
      );
      return;
    }

    final member = Member(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name.trim(),
    );
    members.add(member);
    _repository.members = members.toList();
  }

  void updateMember(String id, String name) {
    if (isUsingFirestoreMembers) {
      final authVm = Get.isRegistered<AuthViewModel>()
          ? Get.find<AuthViewModel>()
          : null;
      unawaited(
        _groupMemberRepository.updateMember(
          groupId: _boundMembersGroupId!,
          managerUid: authVm?.currentUser.value?.uid ?? '',
          isAuthorizedManager: authVm?.isManager ?? false,
          memberId: id,
          name: name,
        ),
      );
      return;
    }

    final int index = members.indexWhere((m) => m.id == id);
    if (index == -1) return;
    members[index] = members[index].copyWith(name: name.trim());
    members.refresh();
    _repository.members = members.toList();
  }

  void deleteMember(String id) {
    if (isUsingFirestoreMembers) {
      final authVm = Get.isRegistered<AuthViewModel>()
          ? Get.find<AuthViewModel>()
          : null;
      unawaited(
        _groupMemberRepository.deleteMember(
          groupId: _boundMembersGroupId!,
          managerUid: authVm?.currentUser.value?.uid ?? '',
          isAuthorizedManager: authVm?.isManager ?? false,
          memberId: id,
        ),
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

  void reorderMembers(int oldIndex, int newIndex) {
    final list = members.toList();
    list.insert(newIndex, list.removeAt(oldIndex));
    members.value = list;
    if (isUsingFirestoreMembers) {
      final authVm = Get.isRegistered<AuthViewModel>()
          ? Get.find<AuthViewModel>()
          : null;
      unawaited(
        _groupMemberRepository.reorderMembers(
          groupId: _boundMembersGroupId!,
          managerUid: authVm?.currentUser.value?.uid ?? '',
          isAuthorizedManager: authVm?.isManager ?? false,
          orderedMemberIds: list.map((m) => m.id).toList(),
        ),
      );
      return;
    }
    _repository.members = list;
  }

  Future<void> saveDayMealsAsync(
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
      await _mealRepository.saveDayMeals(
        groupId: _boundMealsGroupId!,
        recordedByUid: authVm?.currentUser.value?.uid ?? '',
        isAuthorizedManager: authVm?.isManager ?? false,
        date: date,
        mealsMap: mealsMap,
        existingDayMeals: existingDayMeals,
      );
      return;
    }

    mealEntries.removeWhere((e) => e.date == date);
    for (final entry in mealsMap.entries) {
      if (entry.value > 0) {
        mealEntries.add(
          MealEntry(memberId: entry.key, date: date, meals: entry.value),
        );
      }
    }
    _repository.mealEntries = mealEntries.toList();
  }

  void saveDayMeals(String date, Map<String, double> mealsMap) {
    unawaited(saveDayMealsAsync(date, mealsMap));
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
      return;
    }

    mealEntries.removeWhere(
      (e) => e.date == entry.date && e.memberId == entry.memberId,
    );
    if (entry.meals > 0) {
      mealEntries.add(entry);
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
    super.onClose();
  }

  double getMeal(String memberId, String date) {
    try {
      return mealEntries
          .firstWhere((e) => e.memberId == memberId && e.date == date)
          .meals;
    } catch (_) {
      return 0.0;
    }
  }

  Map<String, double> getDayMeals(String date) {
    final map = <String, double>{};
    for (final member in members) {
      map[member.id] = getMeal(member.id, date);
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
      return;
    }

    final normalized = expense.copyWith(
      amount: ExpenseRepository.normalizeAmount(expense.amount),
    );
    expenses.add(normalized);
    _repository.expenses = expenses.toList();
  }

  void addExpense(Expense expense) {
    unawaited(addExpenseAsync(expense));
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
    unawaited(updateExpenseAsync(updated));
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
    unawaited(deleteExpenseAsync(id));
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
    unawaited(addPaymentAsync(payment));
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
    unawaited(updatePaymentAsync(updated));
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
    unawaited(deletePaymentAsync(id));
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

  void addCategory(String name) {
    categories.add(name.trim());
    _repository.categories = categories.toList();
  }

  void deleteCategory(int index) {
    if (index >= 0 && index < categories.length) {
      categories.removeAt(index);
      _repository.categories = categories.toList();
    }
  }

  void addShoppingItem(String name, String quantity) {
    final item = ShoppingItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name.trim(),
      quantity: quantity.trim(),
    );
    shoppingList.add(item);
    _repository.shoppingList = shoppingList.toList();
  }

  void toggleShoppingItem(String id) {
    final index = shoppingList.indexWhere((e) => e.id == id);
    if (index != -1) {
      final item = shoppingList[index];
      shoppingList[index] = item.copyWith(isCompleted: !item.isCompleted);
      shoppingList.refresh();
      _repository.shoppingList = shoppingList.toList();
    }
  }

  void deleteShoppingItem(String id) {
    shoppingList.removeWhere((e) => e.id == id);
    _repository.shoppingList = shoppingList.toList();
  }

  void generateBazaarSchedule(DateTime start, DateTime end, List<String> memberIds) {
    if (memberIds.isEmpty) return;
    
    final newEntries = <BazaarScheduleEntry>[];
    int memberIndex = 0;
    
    for (var date = start; date.isBefore(end.add(const Duration(days: 1))); date = date.add(const Duration(days: 1))) {
      final dateStr = DateFormat('yyyy-MM-dd').format(date);
      bazaarSchedule.removeWhere((e) => e.date == dateStr);
      newEntries.add(BazaarScheduleEntry(date: dateStr, memberId: memberIds[memberIndex]));
      memberIndex = (memberIndex + 1) % memberIds.length;
    }
    
    bazaarSchedule.addAll(newEntries);
    _repository.bazaarSchedule = bazaarSchedule.toList();
  }

  void updateScheduleDate(String dateStr, String memberId) {
    bazaarSchedule.removeWhere((e) => e.date == dateStr);
    bazaarSchedule.add(BazaarScheduleEntry(date: dateStr, memberId: memberId));
    _repository.bazaarSchedule = bazaarSchedule.toList();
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

  String get monthLabel {
    try {
      final parts = selectedMonth.value.split('-');
      if (parts.length < 2) return 'Invalid Month';
      final year = int.tryParse(parts[0]);
      final month = int.tryParse(parts[1]);
      if (year == null || month == null || month < 1 || month > 12) {
        return 'Invalid Month';
      }
      final date = DateTime(year, month);
      return DateFormat('MMMM yyyy').format(date);
    } catch (_) {
      return 'Invalid Month';
    }
  }

  void wipeAllData() {
    members.clear();
    mealEntries.clear();
    expenses.clear();
    payments.clear();
    categories.value = HiveConstants.defaultCategories.toList();
    bazaarSchedule.clear();
    shoppingList.clear();
    _repository.members = [];
    _repository.mealEntries = [];
    _repository.expenses = [];
    _repository.payments = [];
    _repository.categories = HiveConstants.defaultCategories.toList();
    _repository.notes = [];
    _repository.bazaarSchedule = [];
    _repository.shoppingList = [];
  }

  Future<void> generatePdf() async {
    final monthKey = selectedMonth.value;
    final memberList = members.toList();
    final monthExpensesList = expensesForMonth(monthKey);
    final rate = mealRateForMonth(monthKey);
    final totalMealsValue = totalMealsForMonth(monthKey);
    final totalExpensesValue = totalExpensesForMonth(monthKey);

    final pdf = pw.Document();
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        header: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              'Mess Manager Report',
              style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
            ),
            pw.Text(
              'Month: $monthLabel',
              style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey700),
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
                '${totalExpensesValue.toStringAsFixed(2)} BDT',
              ],
              ['Meal Rate', '${rate.toStringAsFixed(4)} BDT/meal'],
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
  }

  Future<void> exportMealHistoryReportPdf(
    MealHistoryReportData reportData, {
    required bool share,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(24),
        header: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              'Meal History Report',
              style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
            ),
            pw.Text(
              'Month: ${reportData.monthLabel}',
              style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey700),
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
            headerDecoration: const pw.BoxDecoration(color: PdfColors.green700),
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
              ['Total meals', reportData.summary.totalMeals.toStringAsFixed(2)],
              [
                'Total meal cost',
                '৳${reportData.summary.totalMealCost.toStringAsFixed(2)}',
              ],
              [
                'Average meal rate',
                '৳${reportData.summary.averageMealRate.toStringAsFixed(4)}',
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
            headerDecoration: const pw.BoxDecoration(color: PdfColors.green700),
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
  }

  Future<void> exportBazaarPdf({required bool share}) async {
    final pdf = pw.Document();
    
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        header: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              'Bazaar Schedule & Shopping List',
              style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
            ),
            pw.Text(
              'Generated on: ${DateFormat('dd MMM yyyy').format(DateTime.now())}',
              style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
            ),
            pw.SizedBox(height: 6),
            pw.Divider(),
          ],
        ),
        build: (_) {
          final sortedSchedule = bazaarSchedule.toList()..sort((a, b) => a.date.compareTo(b.date));
          final futureSchedule = sortedSchedule.where((e) => DateTime.parse(e.date).isAfter(DateTime.now().subtract(const Duration(days: 1)))).toList();
          
          return [
            pw.Text(
              'Shopping List',
              style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 8),
            if (shoppingList.isEmpty)
              pw.Text('No items in the shopping list.', style: const pw.TextStyle(color: PdfColors.grey700))
            else
              pw.TableHelper.fromTextArray(
                headers: ['Item Name', 'Quantity', 'Status'],
                data: shoppingList.map((e) => [
                  e.name,
                  e.quantity,
                  e.isCompleted ? 'Done' : 'Pending'
                ]).toList(),
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
                headerDecoration: const pw.BoxDecoration(color: PdfColors.blueGrey800),
                border: pw.TableBorder.all(color: PdfColors.grey300),
              ),
            pw.SizedBox(height: 24),
            pw.Text(
              'Upcoming Bazaar Schedule',
              style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 8),
            if (futureSchedule.isEmpty)
              pw.Text('No upcoming schedule generated.', style: const pw.TextStyle(color: PdfColors.grey700))
            else
              pw.TableHelper.fromTextArray(
                headers: ['Date', 'Assigned Member'],
                data: futureSchedule.map((e) {
                  final memberName = members.firstWhereOrNull((m) => m.id == e.memberId)?.name ?? 'Unknown';
                  final dateFormatted = DateFormat('EEE, dd MMM yyyy').format(DateTime.parse(e.date));
                  return [dateFormatted, memberName];
                }).toList(),
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
                headerDecoration: const pw.BoxDecoration(color: PdfColors.blueGrey800),
                border: pw.TableBorder.all(color: PdfColors.grey300),
              ),
          ];
        },
      ),
    );

    final bytes = await pdf.save();
    if (share) {
      await Printing.sharePdf(
        bytes: bytes,
        filename: 'bazaar_schedule.pdf',
      );
    } else {
      await Printing.layoutPdf(onLayout: (_) async => bytes);
    }
  }
}
