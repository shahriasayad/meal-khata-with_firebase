import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:meal_khata/data/local/hive/hive_service.dart';
import 'package:meal_khata/data/models/group_model.dart';
import 'package:meal_khata/data/models/membership_model.dart';
import 'package:meal_khata/data/models/mess_models.dart';
import 'package:meal_khata/data/models/user_model.dart';
import 'package:meal_khata/data/repositories/auth_repository.dart';
import 'package:meal_khata/data/repositories/deposit_repository.dart';
import 'package:meal_khata/data/repositories/expense_repository.dart';
import 'package:meal_khata/data/repositories/meal_repository.dart';
import 'package:meal_khata/features/auth/view_models/auth_view_model.dart';
import 'package:meal_khata/features/mess/contribution_history/controller/contribution_history_controller.dart';
import 'package:meal_khata/features/mess/dashboard_screen/controller/dashboard_screen_controller.dart';
import 'package:meal_khata/features/mess/meal_history_report/controller/meal_history_report_controller.dart';
import 'package:meal_khata/features/mess/summary_screen/controller/summary_screen_controller.dart';
import 'package:meal_khata/features/mess/view_models/mess_view_model.dart';

import 'deposit_expense_firestore_test.dart';
import 'meal_firestore_test.dart';

void main() {
  late Directory tempDir;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    tempDir = await Directory.systemTemp.createTemp('meal_khata_step9_');
    Hive.init(tempDir.path);
    await HiveService.instance.init();
  });

  tearDownAll(() async {
    await Hive.close();
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  setUp(() {
    Get.testMode = true;
    Get.reset();
    HiveService.instance.rawMembers = <Member>[];
    HiveService.instance.rawMeals = <MealEntry>[];
    HiveService.instance.rawExpenses = <Expense>[];
    HiveService.instance.rawPayments = <Payment>[];
  });

  final testMembers = const <Member>[
    Member(id: 'm1', name: 'Alice'),
    Member(id: 'm2', name: 'Bob'),
    Member(id: 'm3', name: 'Charlie'),
  ];

  final testMeals = const <MealEntry>[
    MealEntry(memberId: 'm1', date: '2026-11-28', meals: 2.0),
    MealEntry(memberId: 'm2', date: '2026-11-28', meals: 1.5),
    MealEntry(memberId: 'm1', date: '2026-12-01', meals: 2.5),
    MealEntry(memberId: 'm2', date: '2026-12-01', meals: 3.0),
    MealEntry(memberId: 'm1', date: '2026-12-02', meals: 1.5),
    MealEntry(memberId: 'm2', date: '2026-12-02', meals: 2.0),
    MealEntry(memberId: 'm3', date: '2026-12-02', meals: 1.0),
  ];

  final testExpenses = const <Expense>[
    Expense(
      id: 'e_nov',
      date: '2026-11-28',
      amount: 350.0,
      category: 'Bazaar',
      memberId: 'm1',
      note: 'Nov groceries',
    ),
    Expense(
      id: 'e1',
      date: '2026-12-01',
      amount: 600.0,
      category: 'Bazaar',
      memberId: 'm1',
      note: 'Rice & fish',
    ),
    Expense(
      id: 'e2',
      date: '2026-12-02',
      amount: 250.5,
      category: 'Bazaar',
      memberId: 'm2',
      note: 'Vegetables',
    ),
    Expense(
      id: 'e3',
      date: '2026-12-02',
      amount: 149.5,
      category: 'Gas',
      memberId: 'm1',
      note: 'Cylinder',
    ),
  ];

  final testPayments = <Payment>[
    Payment(
      id: '1764316800000',
      memberId: 'm1',
      month: '2026-11',
      amount: 200.0,
      note: 'Nov deposit',
      depositDate: DateTime(2026, 11, 28, 10, 0),
    ),
    Payment(
      id: '1764576000000',
      memberId: 'm1',
      month: '2026-12',
      amount: 500.0,
      note: 'Advance',
      depositDate: DateTime(2026, 12, 1, 9, 0),
    ),
    Payment(
      id: '1764662400000',
      memberId: 'm2',
      month: '2026-12',
      amount: 300.0,
      note: 'Partial',
      depositDate: DateTime(2026, 12, 2, 11, 0),
    ),
  ];

  void signInGroup(AuthViewModel authVm, String groupId) {
    final now = DateTime(2026, 12, 1);
    authVm.currentUser.value = const AuthSessionUser(
      uid: 'mgr-1',
      email: 'mgr@example.com',
      displayName: 'Manager',
    );
    authVm.userProfile.value = UserModel(
      uid: 'mgr-1',
      displayName: 'Manager',
      email: 'mgr@example.com',
      role: MemberRole.manager,
      activeGroupId: groupId,
      createdAt: now,
      updatedAt: now,
    );
    authVm.activeMembership.value = MembershipModel(
      id: 'mgr-1',
      userId: 'mgr-1',
      groupId: groupId,
      displayName: 'Manager',
      role: MemberRole.manager,
      status: MembershipStatus.active,
      joinedAt: now,
      updatedAt: now,
    );
    authVm.activeGroup.value = GroupModel(
      id: groupId,
      name: 'Mess Alpha',
      managerUid: 'mgr-1',
      createdBy: 'mgr-1',
      status: GroupStatus.active,
      createdAt: now,
      updatedAt: now,
    );
  }

  test('Hive vs Firestore parity: identical datasets produce identical calculations and reports', () async {
    // 1. Compute baseline with Hive-backed MessViewModel
    HiveService.instance.rawMembers = testMembers;
    HiveService.instance.rawMeals = testMeals;
    HiveService.instance.rawExpenses = testExpenses;
    HiveService.instance.rawPayments = testPayments;

    final hiveVm = Get.put(MessViewModel());
    hiveVm.setMonth('2026-12');

    final hiveDecTotalMeals = hiveVm.totalMeals;
    final hiveDecTotalExpenses = hiveVm.totalExpenses;
    final hiveDecMealRate = hiveVm.mealRate;
    final hiveDecTotalPaid = hiveVm.totalPaid;
    final hiveDecRemaining = hiveVm.remainingBalance;
    final hiveDecCategories = Map<String, double>.from(
      hiveVm.monthExpenseCategoryBreakdown,
    );
    final hiveDecMemberStats = <String, Map<String, double>>{
      for (final m in testMembers)
        m.id: {
          'meals': hiveVm.memberMeals(m.id),
          'gross': hiveVm.memberGrossCost(m.id),
          'paid': hiveVm.memberPaid(m.id),
          'balance': hiveVm.memberBalance(m.id),
          'shopping': hiveVm.memberShoppingExpenses(m.id),
        },
    };

    final hiveReportCtrl = Get.put(MealHistoryReportController());
    hiveReportCtrl.selectedMonth.value = '2026-12';
    final hiveReport = hiveReportCtrl.reportData.value!;

    final hiveNovRate = hiveVm.mealRateForMonth('2026-11');
    final hiveNovMeals = hiveVm.totalMealsForMonth('2026-11');

    // Reset and clear Hive meals/expenses/payments to ensure Firestore is the sole source
    Get.reset();
    HiveService.instance.rawMembers = testMembers;
    HiveService.instance.rawMeals = <MealEntry>[];
    HiveService.instance.rawExpenses = <Expense>[];
    HiveService.instance.rawPayments = <Payment>[];

    // 2. Compute with Firestore-backed MessViewModel (plus unrelated grp-other noise)
    final mealDs = InMemoryMealDataSource();
    final depositDs = InMemoryDepositDataSource();
    final expenseDs = InMemoryExpenseDataSource();

    mealDs.seed('grp-1', testMeals);
    depositDs.seed('grp-1', testPayments);
    expenseDs.seed('grp-1', testExpenses);

    // Unrelated group data must never contaminate grp-1 calculations
    mealDs.seed('grp-other', const [
      MealEntry(memberId: 'm1', date: '2026-12-01', meals: 99),
    ]);
    expenseDs.seed('grp-other', const [
      Expense(id: 'other_e', date: '2026-12-01', amount: 99999, category: 'Other'),
    ]);
    depositDs.seed('grp-other', [
      Payment(
        id: 'other_p',
        memberId: 'm1',
        month: '2026-12',
        amount: 88888,
        depositDate: DateTime(2026, 12, 1),
      ),
    ]);

    final authVm = Get.put(AuthViewModel(repository: AuthRepository()));
    final fsVm = Get.put(
      MessViewModel(
        mealRepository: MealRepository(dataSource: mealDs),
        depositRepository: DepositRepository(dataSource: depositDs),
        expenseRepository: ExpenseRepository(dataSource: expenseDs),
      ),
    );
    await Future<void>.delayed(Duration.zero);
    fsVm.setMonth('2026-12');
    signInGroup(authVm, 'grp-1');
    await Future<void>.delayed(Duration.zero);

    expect(fsVm.isUsingFirestoreMeals, isTrue);
    expect(fsVm.isUsingFirestoreDeposits, isTrue);
    expect(fsVm.isUsingFirestoreExpenses, isTrue);

    // Verify exact parity for 2026-12
    expect(fsVm.totalMeals, closeTo(hiveDecTotalMeals, 1e-9));
    expect(fsVm.totalExpenses, closeTo(hiveDecTotalExpenses, 1e-9));
    expect(fsVm.mealRate, closeTo(hiveDecMealRate, 1e-9));
    expect(fsVm.totalPaid, closeTo(hiveDecTotalPaid, 1e-9));
    expect(fsVm.remainingBalance, closeTo(hiveDecRemaining, 1e-9));
    expect(fsVm.monthExpenseCategoryBreakdown, equals(hiveDecCategories));

    for (final m in testMembers) {
      final expected = hiveDecMemberStats[m.id]!;
      expect(fsVm.memberMeals(m.id), closeTo(expected['meals']!, 1e-9));
      expect(fsVm.memberGrossCost(m.id), closeTo(expected['gross']!, 1e-9));
      expect(fsVm.memberPaid(m.id), closeTo(expected['paid']!, 1e-9));
      expect(fsVm.memberBalance(m.id), closeTo(expected['balance']!, 1e-9));
      expect(
        fsVm.memberShoppingExpenses(m.id),
        closeTo(expected['shopping']!, 1e-9),
      );
    }

    // Verify exact parity for 2026-11 after switching month
    fsVm.setMonth('2026-11');
    await Future<void>.delayed(Duration.zero);
    expect(fsVm.totalMealsForMonth('2026-11'), closeTo(hiveNovMeals, 1e-9));
    expect(fsVm.mealRateForMonth('2026-11'), closeTo(hiveNovRate, 1e-9));

    // Switch back to 2026-12 and verify MealHistoryReportData parity
    fsVm.setMonth('2026-12');
    await Future<void>.delayed(Duration.zero);
    final fsReportCtrl = Get.put(MealHistoryReportController());
    fsReportCtrl.selectedMonth.value = '2026-12';
    final fsReport = fsReportCtrl.reportData.value!;

    expect(fsReport.rows.length, hiveReport.rows.length);
    expect(
      fsReport.summary.totalMeals,
      closeTo(hiveReport.summary.totalMeals, 1e-9),
    );
    expect(
      fsReport.summary.totalMealCost,
      closeTo(hiveReport.summary.totalMealCost, 1e-9),
    );
    expect(
      fsReport.summary.averageMealRate,
      closeTo(hiveReport.summary.averageMealRate, 1e-9),
    );
    expect(fsReport.summary.totalActiveDays, hiveReport.summary.totalActiveDays);

    for (int i = 0; i < hiveReport.rows.length; i++) {
      expect(fsReport.rows[i].date, hiveReport.rows[i].date);
      expect(
        fsReport.rows[i].dailyTotal,
        closeTo(hiveReport.rows[i].dailyTotal, 1e-9),
      );
      expect(
        fsReport.rows[i].mealCost,
        closeTo(hiveReport.rows[i].mealCost, 1e-9),
      );
    }

    await mealDs.dispose();
    await depositDs.dispose();
    await expenseDs.dispose();
  });

  test('Dashboard, Summary, MealHistory, and ContributionHistory reflect real-time Firestore updates and handle sync errors', () async {
    HiveService.instance.rawMembers = testMembers;
    final mealDs = InMemoryMealDataSource();
    final depositDs = InMemoryDepositDataSource();
    final expenseDs = InMemoryExpenseDataSource();

    final authVm = Get.put(AuthViewModel(repository: AuthRepository()));
    final fsVm = Get.put(
      MessViewModel(
        mealRepository: MealRepository(dataSource: mealDs),
        depositRepository: DepositRepository(dataSource: depositDs),
        expenseRepository: ExpenseRepository(dataSource: expenseDs),
      ),
    );
    await Future<void>.delayed(Duration.zero);
    fsVm.setMonth('2026-12');

    final dashboard = Get.put(DashboardScreenController());
    final summary = Get.put(SummaryScreenController());
    final report = Get.put(MealHistoryReportController());
    report.selectedMonth.value = '2026-12';
    final contrib = Get.put(ContributionHistoryController());

    // Simulate initial stream error on expenses
    expenseDs.failNextStream = true;
    signInGroup(authVm, 'grp-live');
    await Future<void>.delayed(Duration.zero);

    expect(dashboard.syncError, isNotNull);
    expect(summary.syncError, isNotNull);

    // Retry recovers and empty month yields safe 0.0 mealRate (no NaN)
    dashboard.retrySync();
    await Future<void>.delayed(Duration.zero);
    expect(dashboard.syncError, isNull);
    expect(dashboard.mealRate, 0.0);
    expect(dashboard.mealRate.isNaN, isFalse);

    // Push live updates from Firestore
    mealDs.seed('grp-live', const [
      MealEntry(memberId: 'm1', date: '2026-12-05', meals: 4.0),
      MealEntry(memberId: 'm2', date: '2026-12-05', meals: 6.0),
    ]);
    expenseDs.seed('grp-live', const [
      Expense(
        id: 'e_live',
        date: '2026-12-05',
        amount: 1000.0,
        category: 'Bazaar',
        memberId: 'm1',
      ),
    ]);
    depositDs.seed('grp-live', [
      Payment(
        id: 'p_live',
        memberId: 'm1',
        month: '2026-12',
        amount: 600.0,
        depositDate: DateTime(2026, 12, 5),
      ),
    ]);
    await Future<void>.delayed(Duration.zero);

    // Dashboard & Summary reflect live figures
    expect(dashboard.totalMeals, 10.0);
    expect(dashboard.totalExpenses, 1000.0);
    expect(dashboard.mealRate, 100.0);
    expect(dashboard.totalPaid, 600.0);
    expect(dashboard.remainingBalance, -400.0);
    expect(dashboard.memberBalance('m1'), -200.0); // 400 gross - 600 paid = -200 advance
    expect(dashboard.memberBalance('m2'), 600.0); // 600 gross - 0 paid = 600 due

    expect(summary.memberShoppingExpenses('m1'), 1000.0);
    expect(summary.categoryBreakdown(), {'Bazaar': 1000.0});

    // Meal History & Contribution History reflect live figures
    expect(report.reportData.value?.rows.length, 1);
    expect(report.reportData.value?.summary.averageMealRate, 100.0);
    expect(contrib.totalContribution, 600.0);
    expect(contrib.filteredContributions.length, 1);

    await mealDs.dispose();
    await depositDs.dispose();
    await expenseDs.dispose();
  });
}
