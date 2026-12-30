import 'dart:async';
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
import 'package:meal_khata/data/repositories/group_member_repository.dart';
import 'package:meal_khata/data/repositories/meal_repository.dart';
import 'package:meal_khata/features/auth/view_models/auth_view_model.dart';
import 'package:meal_khata/features/mess/contribution_history/controller/contribution_history_controller.dart';
import 'package:meal_khata/features/mess/dashboard_screen/controller/dashboard_screen_controller.dart';
import 'package:meal_khata/features/mess/meal_history_report/controller/meal_history_report_controller.dart';
import 'package:meal_khata/features/mess/view_models/mess_view_model.dart';

import 'deposit_expense_firestore_test.dart';
import 'meal_firestore_test.dart';

class InMemoryGroupMemberDataSource implements GroupMemberDataSource {
  final Map<String, Map<String, MembershipModel>> _store =
      <String, Map<String, MembershipModel>>{};
  final Map<String, StreamController<List<MembershipModel>>> _controllers =
      <String, StreamController<List<MembershipModel>>>{};
  int _counter = 0;

  @override
  bool get isAvailable => true;

  @override
  String generateMemberId(String groupId) => '${groupId}_mem_${++_counter}';

  StreamController<List<MembershipModel>> _controllerFor(String groupId) {
    return _controllers.putIfAbsent(
      groupId,
      () => StreamController<List<MembershipModel>>.broadcast(),
    );
  }

  List<MembershipModel> snapshotFor(String groupId) =>
      _store[groupId]?.values.toList() ?? <MembershipModel>[];

  void seed(String groupId, List<MembershipModel> items) {
    final map = _store.putIfAbsent(groupId, () => <String, MembershipModel>{});
    for (final item in items) {
      map[item.userId] = item;
    }
    _emit(groupId);
  }

  void _emit(String groupId) {
    final controller = _controllers[groupId];
    if (controller != null && !controller.isClosed) {
      controller.add(snapshotFor(groupId));
    }
  }

  @override
  Stream<List<MembershipModel>> watchGroupMembers(String groupId) {
    late final StreamController<List<MembershipModel>> out;
    StreamSubscription<List<MembershipModel>>? sub;
    out = StreamController<List<MembershipModel>>(
      onListen: () {
        out.add(snapshotFor(groupId));
        sub = _controllerFor(groupId).stream.listen(
          out.add,
          onError: out.addError,
        );
      },
      onCancel: () => sub?.cancel(),
    );
    return out.stream;
  }

  @override
  Future<void> saveMember(MembershipModel membership) async {
    final map = _store.putIfAbsent(
      membership.groupId,
      () => <String, MembershipModel>{},
    );
    map[membership.userId] = membership;
    _emit(membership.groupId);
  }

  @override
  Future<void> updateMemberName({
    required String groupId,
    required String memberId,
    required String displayName,
    required DateTime now,
  }) async {
    final existing = _store[groupId]?[memberId];
    if (existing == null) return;
    _store[groupId]![memberId] = existing.copyWith(
      displayName: displayName,
      updatedAt: now,
    );
    _emit(groupId);
  }

  @override
  Future<void> deleteMember({
    required String groupId,
    required String memberId,
  }) async {
    _store[groupId]?.remove(memberId);
    _emit(groupId);
  }

  @override
  Future<void> reorderMembers({
    required String groupId,
    required List<String> orderedMemberIds,
    required DateTime now,
  }) async {
    final map = _store[groupId];
    if (map == null) return;
    for (int i = 0; i < orderedMemberIds.length; i++) {
      final existing = map[orderedMemberIds[i]];
      if (existing != null) {
        map[orderedMemberIds[i]] = existing.copyWith(
          sortOrder: i,
          updatedAt: now,
        );
      }
    }
    _emit(groupId);
  }

  Future<void> dispose() async {
    for (final c in _controllers.values) {
      await c.close();
    }
    _controllers.clear();
  }
}

void main() {
  late Directory tempDir;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    tempDir = await Directory.systemTemp.createTemp('meal_khata_2groups_');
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

  test('Two Mess Groups in the same Firestore database remain completely isolated across members, meals, deposits, expenses, calculations, and reports', () async {
    final now = DateTime(2026, 12, 1);
    final memberDs = InMemoryGroupMemberDataSource();
    final mealDs = InMemoryMealDataSource();
    final depositDs = InMemoryDepositDataSource();
    final expenseDs = InMemoryExpenseDataSource();

    // Seed Group A (North Mess)
    memberDs.seed('mess-group-a', [
      MembershipModel(
        id: 'a1',
        groupId: 'mess-group-a',
        userId: 'a1',
        displayName: 'Alice A',
        role: MemberRole.manager,
        status: MembershipStatus.active,
        sortOrder: 0,
        joinedAt: now,
        updatedAt: now,
      ),
      MembershipModel(
        id: 'a2',
        groupId: 'mess-group-a',
        userId: 'a2',
        displayName: 'Bob A',
        role: MemberRole.member,
        status: MembershipStatus.active,
        sortOrder: 1,
        joinedAt: now,
        updatedAt: now,
      ),
    ]);
    mealDs.seed('mess-group-a', const [
      MealEntry(groupId: 'mess-group-a', memberId: 'a1', date: '2026-12-05', meals: 4.0),
      MealEntry(groupId: 'mess-group-a', memberId: 'a2', date: '2026-12-05', meals: 6.0),
    ]);
    expenseDs.seed('mess-group-a', const [
      Expense(
        id: 'exp_a1',
        groupId: 'mess-group-a',
        date: '2026-12-05',
        amount: 1000.0,
        category: 'Bazaar',
        memberId: 'a1',
      ),
    ]);
    depositDs.seed('mess-group-a', [
      Payment(
        id: 'dep_a1',
        groupId: 'mess-group-a',
        memberId: 'a1',
        month: '2026-12',
        amount: 500.0,
        depositDate: DateTime(2026, 12, 5),
      ),
    ]);

    // Seed Group B (South Mess)
    memberDs.seed('mess-group-b', [
      MembershipModel(
        id: 'b1',
        groupId: 'mess-group-b',
        userId: 'b1',
        displayName: 'Zara B',
        role: MemberRole.manager,
        status: MembershipStatus.active,
        sortOrder: 0,
        joinedAt: now,
        updatedAt: now,
      ),
    ]);
    mealDs.seed('mess-group-b', const [
      MealEntry(groupId: 'mess-group-b', memberId: 'b1', date: '2026-12-05', meals: 2.0),
    ]);
    expenseDs.seed('mess-group-b', const [
      Expense(
        id: 'exp_b1',
        groupId: 'mess-group-b',
        date: '2026-12-05',
        amount: 300.0,
        category: 'Gas',
        memberId: 'b1',
      ),
    ]);
    depositDs.seed('mess-group-b', [
      Payment(
        id: 'dep_b1',
        groupId: 'mess-group-b',
        memberId: 'b1',
        month: '2026-12',
        amount: 400.0,
        depositDate: DateTime(2026, 12, 5),
      ),
    ]);

    final authVm = Get.put(AuthViewModel(repository: AuthRepository()));
    final messVm = Get.put(
      MessViewModel(
        groupMemberRepository: GroupMemberRepository(dataSource: memberDs),
        mealRepository: MealRepository(dataSource: mealDs),
        depositRepository: DepositRepository(dataSource: depositDs),
        expenseRepository: ExpenseRepository(dataSource: expenseDs),
      ),
    );
    await Future<void>.delayed(Duration.zero);
    messVm.setMonth('2026-12');

    final dashboard = Get.put(DashboardScreenController());
    final report = Get.put(MealHistoryReportController());
    report.selectedMonth.value = '2026-12';
    final contrib = Get.put(ContributionHistoryController());

    void switchToGroup({required String groupId, required String managerUid}) {
      authVm.currentUser.value = AuthSessionUser(
        uid: managerUid,
        email: '$managerUid@example.com',
        displayName: managerUid,
      );
      authVm.userProfile.value = UserModel(
        uid: managerUid,
        displayName: managerUid,
        email: '$managerUid@example.com',
        role: MemberRole.manager,
        activeGroupId: groupId,
        createdAt: now,
        updatedAt: now,
      );
      authVm.activeMembership.value = MembershipModel(
        id: managerUid,
        userId: managerUid,
        groupId: groupId,
        displayName: managerUid,
        role: MemberRole.manager,
        status: MembershipStatus.active,
        joinedAt: now,
        updatedAt: now,
      );
      authVm.activeGroup.value = GroupModel(
        id: groupId,
        name: groupId,
        managerUid: managerUid,
        createdBy: managerUid,
        status: GroupStatus.active,
        createdAt: now,
        updatedAt: now,
      );
    }

    // 1. Bind Group A -> verify only Group A data is visible
    switchToGroup(groupId: 'mess-group-a', managerUid: 'a1');
    await Future<void>.delayed(Duration.zero);

    expect(messVm.members.map((m) => m.name).toList(), ['Alice A', 'Bob A']);
    expect(dashboard.totalMeals, 10.0);
    expect(dashboard.totalExpenses, 1000.0);
    expect(dashboard.mealRate, 100.0);
    expect(dashboard.totalPaid, 500.0);
    expect(report.reportData.value?.summary.totalMeals, 10.0);
    expect(contrib.totalContribution, 500.0);

    // Manager A adds a member and an expense in Group A -> Group B must stay untouched
    messVm.addMember('Charlie A');
    await messVm.addExpenseAsync(
      const Expense(
        id: 'exp_a2',
        date: '2026-12-06',
        amount: 200.0,
        category: 'Bazaar',
        memberId: 'a2',
      ),
    );
    await Future<void>.delayed(Duration.zero);
    expect(messVm.members.length, 3);
    expect(dashboard.totalExpenses, 1200.0);

    // 2. Switch to Group B -> verify zero bleed-over from Group A
    switchToGroup(groupId: 'mess-group-b', managerUid: 'b1');
    await Future<void>.delayed(Duration.zero);

    expect(messVm.members.map((m) => m.name).toList(), ['Zara B']);
    expect(dashboard.totalMeals, 2.0);
    expect(dashboard.totalExpenses, 300.0);
    expect(dashboard.mealRate, 150.0);
    expect(dashboard.totalPaid, 400.0);
    expect(dashboard.remainingBalance, 100.0);
    expect(report.reportData.value?.summary.totalMeals, 2.0);
    expect(contrib.totalContribution, 400.0);

    // 3. Sign out (activeGroup = null) -> verify all group data cleared cleanly
    authVm.activeGroup.value = null;
    await Future<void>.delayed(Duration.zero);
    expect(messVm.members, isEmpty);
    expect(messVm.mealEntries, isEmpty);
    expect(messVm.expenses, isEmpty);
    expect(messVm.payments, isEmpty);

    await memberDs.dispose();
    await mealDs.dispose();
    await depositDs.dispose();
    await expenseDs.dispose();
  });
}
