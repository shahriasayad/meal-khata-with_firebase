import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:meal_khata/data/local/hive/hive_service.dart';
import 'package:meal_khata/data/models/group_model.dart';
import 'package:meal_khata/data/models/invitation_model.dart';
import 'package:meal_khata/data/models/membership_model.dart';
import 'package:meal_khata/data/models/mess_models.dart';
import 'package:meal_khata/data/models/note_model.dart';
import 'package:meal_khata/data/models/user_model.dart';
import 'package:meal_khata/data/repositories/auth_repository.dart';
import 'package:meal_khata/data/repositories/deposit_repository.dart';
import 'package:meal_khata/data/repositories/expense_repository.dart';
import 'package:meal_khata/data/repositories/group_member_repository.dart';
import 'package:meal_khata/data/repositories/group_repository.dart';
import 'package:meal_khata/data/repositories/meal_repository.dart';
import 'package:meal_khata/data/repositories/notes_repository.dart';
import 'package:meal_khata/data/repositories/role_repository.dart';
import 'package:meal_khata/features/auth/view_models/auth_view_model.dart';
import 'package:meal_khata/features/mess/categories_screen/controller/categories_screen_controller.dart';
import 'package:meal_khata/features/mess/contribution_history/controller/contribution_history_controller.dart';
import 'package:meal_khata/features/mess/meal_entry_screen/controller/meal_entry_screen_controller.dart';
import 'package:meal_khata/features/mess/meal_history_report/controller/meal_history_report_controller.dart';
import 'package:meal_khata/features/mess/view_models/mess_view_model.dart';
import 'package:meal_khata/features/notes/controller/notes_controller.dart';

import 'deposit_expense_firestore_test.dart';
import 'group_management_test.dart';
import 'meal_firestore_test.dart';
import 'two_group_isolation_test.dart';

class CountingGroupDataSource extends InMemoryGroupBackend {
  int fetchMembershipCalls = 0;
  int fetchGroupCalls = 0;
  int fetchGroupSettingsCalls = 0;
  int saveGroupCalls = 0;
  int saveGroupSettingsCalls = 0;

  @override
  Future<MembershipModel?> fetchMembership(String groupId, String userId) {
    fetchMembershipCalls++;
    return super.fetchMembership(groupId, userId);
  }

  @override
  Future<GroupModel?> fetchGroup(String groupId) {
    fetchGroupCalls++;
    return super.fetchGroup(groupId);
  }

  @override
  Future<GroupSettingsModel?> fetchGroupSettings(String groupId) {
    fetchGroupSettingsCalls++;
    return super.fetchGroupSettings(groupId);
  }

  @override
  Future<void> saveGroup(GroupModel group) {
    saveGroupCalls++;
    return super.saveGroup(group);
  }

  @override
  Future<void> saveGroupSettings(GroupSettingsModel settings) {
    saveGroupSettingsCalls++;
    return super.saveGroupSettings(settings);
  }
}

class CountingMealDataSource extends InMemoryMealDataSource
    implements OneTimeMealDataSource {
  int commitDayMealsCalls = 0;
  int totalUpsertedMeals = 0;
  int totalDeletedMeals = 0;
  int fetchMonthMealsCalls = 0;
  int fetchDailyMealsCalls = 0;

  @override
  Future<List<MealEntry>> fetchMonthMeals(
    String groupId,
    String monthKey,
  ) async {
    fetchMonthMealsCalls++;
    return snapshotFor(groupId).where((e) => e.monthKey == monthKey).toList();
  }

  @override
  Future<List<MealEntry>> fetchDailyMeals(String groupId, String date) async {
    fetchDailyMealsCalls++;
    return snapshotFor(groupId).where((e) => e.date == date).toList();
  }

  @override
  Future<void> commitDayMeals({
    required String groupId,
    required String recordedByUid,
    required List<MealEntry> upserts,
    required List<String> deleteIds,
    required DateTime now,
  }) async {
    commitDayMealsCalls++;
    totalUpsertedMeals += upserts.length;
    totalDeletedMeals += deleteIds.length;
    await super.commitDayMeals(
      groupId: groupId,
      recordedByUid: recordedByUid,
      upserts: upserts,
      deleteIds: deleteIds,
      now: now,
    );
  }
}

class CountingDepositDataSource extends InMemoryDepositDataSource
    implements PaginatedDepositDataSource {
  int upsertCalls = 0;
  int fetchPageCalls = 0;

  @override
  Future<void> upsertDeposit({
    required String groupId,
    required String recordedByUid,
    required Payment payment,
    required DateTime now,
  }) {
    upsertCalls++;
    return super.upsertDeposit(
      groupId: groupId,
      recordedByUid: recordedByUid,
      payment: payment,
      now: now,
    );
  }

  @override
  Future<List<Payment>> fetchMonthDeposits(
    String groupId,
    String monthKey,
  ) async {
    return snapshotFor(groupId).where((p) => p.month == monthKey).toList();
  }

  @override
  Future<DepositPage> fetchDepositsPage(
    String groupId, {
    int limit = 25,
    Object? startAfterCursor,
    String? memberId,
    String? monthKey,
  }) async {
    fetchPageCalls++;
    var items = snapshotFor(groupId);
    if (memberId != null && memberId.isNotEmpty) {
      items = items.where((p) => p.memberId == memberId).toList();
    }
    if (monthKey != null && monthKey.isNotEmpty) {
      items = items.where((p) => p.month == monthKey).toList();
    }
    items.sort((a, b) => b.date.compareTo(a.date));
    final start = startAfterCursor is int ? startAfterCursor : 0;
    if (start >= items.length) {
      return const DepositPage(items: <Payment>[], hasMore: false);
    }
    final end = (start + limit).clamp(0, items.length);
    return DepositPage(
      items: items.sublist(start, end),
      lastCursor: end < items.length ? end : null,
      hasMore: end < items.length,
    );
  }
}

class CountingExpenseDataSource extends InMemoryExpenseDataSource
    implements OneTimeExpenseDataSource {
  int upsertCalls = 0;
  int fetchMonthCalls = 0;

  @override
  Future<void> upsertExpense({
    required String groupId,
    required String recordedByUid,
    required Expense expense,
    required DateTime now,
  }) {
    upsertCalls++;
    return super.upsertExpense(
      groupId: groupId,
      recordedByUid: recordedByUid,
      expense: expense,
      now: now,
    );
  }

  @override
  Future<List<Expense>> fetchMonthExpenses(
    String groupId,
    String monthKey,
  ) async {
    fetchMonthCalls++;
    return snapshotFor(groupId).where((e) => e.monthKey == monthKey).toList();
  }
}

class CountingMemberDataSource extends InMemoryGroupMemberDataSource
    implements OptimizedGroupMemberDataSource {
  int updateNameCalls = 0;
  int changedReorderDocsWritten = 0;

  @override
  Future<void> updateMemberName({
    required String groupId,
    required String memberId,
    required String displayName,
    required DateTime now,
  }) {
    updateNameCalls++;
    return super.updateMemberName(
      groupId: groupId,
      memberId: memberId,
      displayName: displayName,
      now: now,
    );
  }

  @override
  Future<void> reorderChangedMembers({
    required String groupId,
    required Map<String, int> changedSortOrders,
    required DateTime now,
  }) async {
    changedReorderDocsWritten += changedSortOrders.length;
    final current = snapshotFor(groupId);
    final updated = current
        .map(
          (m) => changedSortOrders.containsKey(m.userId)
              ? m.copyWith(
                  sortOrder: changedSortOrders[m.userId],
                  updatedAt: now,
                )
              : m,
        )
        .toList();
    seed(groupId, updated);
  }
}

class CountingOptimizedRoleDataSource extends InMemoryGroupBackend
    implements OptimizedRoleDataSource {
  int fetchGroupMembersCalls = 0;
  int fetchPendingMembersCalls = 0;
  int fetchInvitationsPageCalls = 0;

  @override
  Future<List<MembershipModel>> fetchGroupMembers(String groupId) {
    fetchGroupMembersCalls++;
    return super.fetchGroupMembers(groupId);
  }

  @override
  Future<List<MembershipModel>> fetchPendingGroupMembers(String groupId) async {
    fetchPendingMembersCalls++;
    final all = await super.fetchGroupMembers(groupId);
    return all.where((m) => m.isPending).toList();
  }

  @override
  Future<InvitationPage> fetchGroupInvitationsPage(
    String groupId, {
    int limit = 25,
    Object? startAfterCursor,
  }) async {
    fetchInvitationsPageCalls++;
    final all = await fetchGroupInvitations(groupId)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final start = startAfterCursor is int ? startAfterCursor : 0;
    if (start >= all.length) {
      return const InvitationPage(items: <InvitationModel>[], hasMore: false);
    }
    final end = (start + limit).clamp(0, all.length);
    return InvitationPage(
      items: all.sublist(start, end),
      lastCursor: end < all.length ? end : null,
      hasMore: end < all.length,
    );
  }
}

class InMemoryPaginatedNoticeDataSource implements PaginatedNoticeDataSource {
  final Map<String, Map<String, Note>> _store = <String, Map<String, Note>>{};
  int watchCalls = 0;
  int fetchPageCalls = 0;
  int saveCalls = 0;
  int partialUpdateCalls = 0;
  int _counter = 0;

  @override
  bool get isAvailable => true;

  @override
  String generateNoticeId(String groupId) => 'note_${++_counter}';

  void seed(String groupId, List<Note> items) {
    final map = _store.putIfAbsent(groupId, () => <String, Note>{});
    for (final note in items) {
      map[note.id] = note;
    }
  }

  @override
  Stream<List<Note>> watchGroupNotices(String groupId) {
    watchCalls++;
    return Stream<List<Note>>.value(
      _store[groupId]?.values.toList() ?? const <Note>[],
    );
  }

  @override
  Future<NoticePage> fetchGroupNoticesPage(
    String groupId, {
    int limit = 20,
    Object? startAfterCursor,
  }) async {
    fetchPageCalls++;
    final all = (_store[groupId]?.values.toList() ?? <Note>[])
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    final start = startAfterCursor is int ? startAfterCursor : 0;
    if (start >= all.length) {
      return const NoticePage(items: <Note>[], hasMore: false);
    }
    final end = (start + limit).clamp(0, all.length);
    return NoticePage(
      items: all.sublist(start, end),
      lastCursor: end < all.length ? end : null,
      hasMore: end < all.length,
    );
  }

  @override
  Future<void> saveNotice({
    required String groupId,
    required Note notice,
  }) async {
    saveCalls++;
    _store.putIfAbsent(groupId, () => <String, Note>{})[notice.id] = notice;
  }

  @override
  Future<void> updateNoticeFields({
    required String groupId,
    required String noticeId,
    required String title,
    required String content,
    required bool isPinned,
    required DateTime now,
  }) async {
    partialUpdateCalls++;
    final existing = _store[groupId]?[noticeId];
    if (existing == null) return;
    _store[groupId]![noticeId] = existing.copyWith(
      title: title,
      content: content,
      isPinned: isPinned,
      updatedAt: now,
    );
  }

  @override
  Future<void> addReply({
    required String groupId,
    required String noticeId,
    required NoticeReply reply,
    required DateTime now,
  }) async {
    final existing = _store[groupId]?[noticeId];
    if (existing == null) return;
    _store[groupId]![noticeId] = existing.copyWith(
      replies: <NoticeReply>[...existing.replies, reply],
      updatedAt: now,
    );
  }

  @override
  Future<void> togglePin({
    required String groupId,
    required String noticeId,
    required bool isPinned,
    required DateTime now,
  }) async {
    final existing = _store[groupId]?[noticeId];
    if (existing == null) return;
    _store[groupId]![noticeId] = existing.copyWith(
      isPinned: isPinned,
      updatedAt: now,
    );
  }

  @override
  Future<void> deleteNotice({
    required String groupId,
    required String noticeId,
  }) async {
    _store[groupId]?.remove(noticeId);
  }
}

void main() {
  late Directory tempDir;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    tempDir = await Directory.systemTemp.createTemp('meal_khata_opt_audit_');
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
    HiveService.instance.rawNotes = <Note>[];
  });

  group('Firestore Read/Write Minimization & Deduplication', () {
    test('saveDayMeals writes ONLY changed/added/deleted docs and skips no-op saves', () async {
      final mealDs = CountingMealDataSource();
      final repo = MealRepository(dataSource: mealDs);
      addTearDown(mealDs.dispose);

      // Initial save of 3 members -> 3 writes
      final firstWrite = await repo.saveDayMeals(
        groupId: 'grp-1',
        recordedByUid: 'mgr-1',
        isAuthorizedManager: true,
        date: '2026-12-10',
        mealsMap: {'m1': 2.0, 'm2': 3.0, 'm3': 1.5},
      );
      expect(firstWrite, isTrue);
      expect(mealDs.commitDayMealsCalls, 1);
      expect(mealDs.totalUpsertedMeals, 3);

      // Saving the exact same map -> 0 Firestore writes
      final noOp = await repo.saveDayMeals(
        groupId: 'grp-1',
        recordedByUid: 'mgr-1',
        isAuthorizedManager: true,
        date: '2026-12-10',
        mealsMap: {'m1': 2.0, 'm2': 3.0, 'm3': 1.5},
        existingDayMeals: mealDs.snapshotFor('grp-1'),
      );
      expect(noOp, isFalse);
      expect(mealDs.commitDayMealsCalls, 1);
      expect(mealDs.totalUpsertedMeals, 3);

      // Changing ONLY m2 and zeroing m3 -> 1 upsert + 1 delete (m1 skipped!)
      final deltaWrite = await repo.saveDayMeals(
        groupId: 'grp-1',
        recordedByUid: 'mgr-1',
        isAuthorizedManager: true,
        date: '2026-12-10',
        mealsMap: {'m1': 2.0, 'm2': 2.5, 'm3': 0.0},
        existingDayMeals: mealDs.snapshotFor('grp-1'),
      );
      expect(deltaWrite, isTrue);
      expect(mealDs.commitDayMealsCalls, 2);
      expect(mealDs.totalUpsertedMeals, 4); // 3 + 1
      expect(mealDs.totalDeletedMeals, 1);
    });

    test('updateDeposit, updateExpense, updateMember, updateGroup, and reorderMembers skip redundant writes', () async {
      final depositDs = CountingDepositDataSource();
      final depositRepo = DepositRepository(dataSource: depositDs);
      addTearDown(depositDs.dispose);

      final depDate = DateTime(2026, 12, 5, 10, 0);
      final createdDep = await depositRepo.addDeposit(
        groupId: 'grp-1',
        recordedByUid: 'mgr-1',
        isAuthorizedManager: true,
        payment: Payment(
          id: 'p1',
          memberId: 'm1',
          month: '2026-12',
          amount: 500,
          note: 'Cash',
          depositDate: depDate,
        ),
      );
      expect(depositDs.upsertCalls, 1);
      // Identical update -> skipped
      await depositRepo.updateDeposit(
        groupId: 'grp-1',
        recordedByUid: 'mgr-1',
        isAuthorizedManager: true,
        updated: createdDep,
        existing: createdDep,
      );
      expect(depositDs.upsertCalls, 1);

      // Reject non-finite amounts
      await expectLater(
        () => depositRepo.addDeposit(
          groupId: 'grp-1',
          recordedByUid: 'mgr-1',
          isAuthorizedManager: true,
          payment: const Payment(
            id: 'p_inf',
            memberId: 'm1',
            month: '2026-12',
            amount: double.infinity,
          ),
        ),
        throwsA(isA<RoleAuthorizationException>()),
      );

      final expenseDs = CountingExpenseDataSource();
      final expenseRepo = ExpenseRepository(dataSource: expenseDs);
      addTearDown(expenseDs.dispose);

      final createdExp = await expenseRepo.addExpense(
        groupId: 'grp-1',
        recordedByUid: 'mgr-1',
        isAuthorizedManager: true,
        expense: const Expense(
          id: 'e1',
          date: '2026-12-05',
          amount: 250,
          category: 'Bazaar',
          memberId: 'm1',
          note: 'Rice',
        ),
      );
      expect(expenseDs.upsertCalls, 1);
      await expenseRepo.updateExpense(
        groupId: 'grp-1',
        recordedByUid: 'mgr-1',
        isAuthorizedManager: true,
        updated: createdExp,
        existing: createdExp,
      );
      expect(expenseDs.upsertCalls, 1);

      // Member name no-op & incremental reorder diffing (only 2 of 4 changed)
      final memberDs = CountingMemberDataSource();
      final memberRepo = GroupMemberRepository(dataSource: memberDs);
      addTearDown(memberDs.dispose);

      final now = DateTime(2026, 12, 1);
      memberDs.seed('grp-1', [
        for (int i = 0; i < 4; i++)
          MembershipModel(
            id: 'm$i',
            groupId: 'grp-1',
            userId: 'm$i',
            displayName: 'Member $i',
            role: i == 0 ? MemberRole.manager : MemberRole.member,
            status: MembershipStatus.active,
            sortOrder: i,
            joinedAt: now,
            updatedAt: now,
          ),
      ]);

      await memberRepo.updateMember(
        groupId: 'grp-1',
        managerUid: 'm0',
        isAuthorizedManager: true,
        memberId: 'm1',
        name: 'Member 1',
        previousName: 'Member 1',
      );
      expect(memberDs.updateNameCalls, 0);

      await memberRepo.reorderMembers(
        groupId: 'grp-1',
        managerUid: 'm0',
        isAuthorizedManager: true,
        orderedMemberIds: const ['m0', 'm2', 'm1', 'm3'],
        existingSortOrders: const {'m0': 0, 'm1': 1, 'm2': 2, 'm3': 3},
      );
      // Only m2 and m1 changed sortOrder (m0 and m3 untouched)
      expect(memberDs.changedReorderDocsWritten, 2);
    });

    test('getUserGroupsWithMemberships eliminates redundant membership reads on startup', () async {
      final backend = CountingGroupDataSource();
      final groupRepo = GroupRepository(dataSource: backend);

      final now = DateTime(2026, 12, 1);
      final manager = UserModel(
        uid: 'mgr_1',
        displayName: 'Manager',
        email: 'mgr@example.com',
        role: MemberRole.manager,
        createdAt: now,
        updatedAt: now,
      );
      final created = await groupRepo.createGroup(
        creator: manager,
        name: 'Mess One',
      );
      final userWithGroup = manager.copyWith(
        activeGroupId: created.group.id,
        groupIds: <String>[created.group.id],
      );

      backend.fetchMembershipCalls = 0;
      backend.fetchGroupCalls = 0;

      final loaded = await groupRepo.getUserGroupsWithMemberships(
        user: userWithGroup,
      );
      expect(loaded.groups.length, 1);
      expect(loaded.membershipsByGroupId[created.group.id], isNotNull);
      // Zero duplicate fetchMembership calls because collectionGroup returned it
      expect(backend.fetchMembershipCalls, 0);
      expect(backend.fetchGroupCalls, 1);

      // Passing verifiedMembership to getGroupSettings avoids another membership read
      await groupRepo.getGroupSettings(
        groupId: created.group.id,
        requesterUid: manager.uid,
        verifiedMembership: loaded.membershipsByGroupId[created.group.id],
      );
      expect(backend.fetchMembershipCalls, 0);

      // No-op group update writes 0 times
      backend.saveGroupCalls = 0;
      await groupRepo.updateGroup(
        groupId: created.group.id,
        managerUid: manager.uid,
        name: 'Mess One',
        status: GroupStatus.active,
        verifiedMembership: loaded.membershipsByGroupId[created.group.id],
        existingGroup: created.group,
      );
      expect(backend.saveGroupCalls, 0);
    });

    test('RoleRepository uses pending-only query and paginated invitations', () async {
      final backend = CountingOptimizedRoleDataSource();
      final groupRepo = GroupRepository(dataSource: backend);
      final roleRepo = RoleRepository(dataSource: backend);

      final now = DateTime(2026, 12, 1);
      final manager = UserModel(
        uid: 'mgr_1',
        displayName: 'Manager',
        email: 'mgr@example.com',
        role: MemberRole.manager,
        createdAt: now,
        updatedAt: now,
      );
      final created = await groupRepo.createGroup(
        creator: manager,
        name: 'Mess Paginated',
      );
      final groupId = created.group.id;

      await backend.saveMembership(
        MembershipModel(
          id: 'pending_1',
          groupId: groupId,
          userId: 'pending_1',
          displayName: 'Pending User',
          role: MemberRole.member,
          status: MembershipStatus.pending,
          joinedAt: now,
          updatedAt: now,
        ),
      );

      final pending = await roleRepo.getPendingMembershipRequests(
        groupId: groupId,
        managerUid: manager.uid,
        verifiedMembership: created.founderMembership,
      );
      expect(pending.length, 1);
      expect(backend.fetchPendingMembersCalls, 1);
      expect(backend.fetchGroupMembersCalls, 0);

      // Generate 3 invitations and paginate with limit 2
      for (int i = 0; i < 3; i++) {
        await roleRepo.generateInvitationCode(
          groupId: groupId,
          groupName: created.group.name,
          manager: manager,
          verifiedMembership: created.founderMembership,
        );
      }

      final page1 = await roleRepo.getGroupInvitationsPage(
        groupId: groupId,
        managerUid: manager.uid,
        limit: 2,
        verifiedMembership: created.founderMembership,
      );
      expect(page1.items.length, 2);
      expect(page1.hasMore, isTrue);

      final page2 = await roleRepo.getGroupInvitationsPage(
        groupId: groupId,
        managerUid: manager.uid,
        limit: 2,
        startAfterCursor: page1.lastCursor,
        verifiedMembership: created.founderMembership,
      );
      expect(page2.items.length, 1);
      expect(page2.hasMore, isFalse);
      expect(backend.fetchInvitationsPageCalls, 2);
    });
  });

  group('Production Audit Bug Fixes', () {
    test('Memoized monthly calculations update synchronously on RxList mutations', () {
      final vm = Get.put(MessViewModel());
      vm.setMonth('2026-12');
      vm.members.assignAll(const [
        Member(id: 'm1', name: 'Alice'),
        Member(id: 'm2', name: 'Bob'),
      ]);

      vm.mealEntries.assignAll(const [
        MealEntry(memberId: 'm1', date: '2026-12-01', meals: 2.0),
      ]);
      expect(vm.totalMeals, 2.0);
      expect(vm.dailyMealTotalForDate('2026-12-01'), 2.0);

      // Immediate synchronous mutation must invalidate memoized snapshot
      vm.mealEntries.add(
        const MealEntry(memberId: 'm2', date: '2026-12-01', meals: 3.0),
      );
      expect(vm.totalMeals, 5.0);
      expect(vm.dailyMealTotalForDate('2026-12-01'), 5.0);

      vm.expenses.add(
        const Expense(
          id: 'e1',
          date: '2026-12-01',
          amount: 500.0,
          category: 'Bazaar',
          memberId: 'm1',
        ),
      );
      expect(vm.mealRate, 100.0);
      expect(vm.memberGrossCost('m1'), 200.0);

      vm.payments.add(
        Payment(
          id: 'p1',
          memberId: 'm1',
          month: '2026-12',
          amount: 250.0,
          depositDate: DateTime(2026, 12, 1),
        ),
      );
      expect(vm.memberBalance('m1'), -50.0);
    });

    test('MealHistoryReport loads non-selected historical months via cached one-time Firestore fetch', () async {
      final mealDs = CountingMealDataSource();
      final expenseDs = CountingExpenseDataSource();
      addTearDown(mealDs.dispose);
      addTearDown(expenseDs.dispose);

      mealDs.seed('grp-1', const [
        MealEntry(groupId: 'grp-1', memberId: 'm1', date: '2026-11-15', meals: 4.0),
        MealEntry(groupId: 'grp-1', memberId: 'm1', date: '2026-12-10', meals: 2.0),
      ]);
      expenseDs.seed('grp-1', const [
        Expense(
          id: 'e_nov',
          groupId: 'grp-1',
          date: '2026-11-15',
          amount: 400.0,
          category: 'Bazaar',
          memberId: 'm1',
        ),
        Expense(
          id: 'e_dec',
          groupId: 'grp-1',
          date: '2026-12-10',
          amount: 300.0,
          category: 'Bazaar',
          memberId: 'm1',
        ),
      ]);

      final now = DateTime(2026, 12, 1);
      final authVm = Get.put(AuthViewModel(repository: AuthRepository()));
      final messVm = Get.put(
        MessViewModel(
          mealRepository: MealRepository(dataSource: mealDs),
          expenseRepository: ExpenseRepository(dataSource: expenseDs),
        ),
      );
      await Future<void>.delayed(Duration.zero);
      messVm.members.assignAll(const [Member(id: 'm1', name: 'Alice')]);
      messVm.setMonth('2026-12');

      authVm.currentUser.value = const AuthSessionUser(
        uid: 'mgr-1',
        email: 'mgr@example.com',
        displayName: 'Mgr',
      );
      authVm.activeMembership.value = MembershipModel(
        id: 'mgr-1',
        userId: 'mgr-1',
        groupId: 'grp-1',
        displayName: 'Mgr',
        role: MemberRole.manager,
        status: MembershipStatus.active,
        joinedAt: now,
        updatedAt: now,
      );
      authVm.activeGroup.value = GroupModel(
        id: 'grp-1',
        name: 'Mess',
        managerUid: 'mgr-1',
        createdBy: 'mgr-1',
        createdAt: now,
        updatedAt: now,
      );
      await Future<void>.delayed(Duration.zero);

      final reportCtrl = Get.put(MealHistoryReportController());
      expect(reportCtrl.selectedMonth.value, '2026-12');
      expect(reportCtrl.reportData.value?.summary.totalMeals, 2.0);
      expect(mealDs.fetchMonthMealsCalls, 0);

      // Navigate back to November -> triggers 1 one-time cached fetch (no extra stream)
      reportCtrl.prevMonth();
      await Future<void>.delayed(Duration.zero);
      expect(reportCtrl.selectedMonth.value, '2026-11');
      expect(reportCtrl.reportData.value?.summary.totalMeals, 4.0);
      expect(reportCtrl.reportData.value?.summary.averageMealRate, 100.0);
      expect(mealDs.fetchMonthMealsCalls, 1);
      expect(expenseDs.fetchMonthCalls, 1);

      // Returning to Dec then back to Nov hits in-memory cache -> 0 new Firestore reads!
      reportCtrl.nextMonth();
      await Future<void>.delayed(Duration.zero);
      reportCtrl.prevMonth();
      await Future<void>.delayed(Duration.zero);
      expect(mealDs.fetchMonthMealsCalls, 1);
      expect(expenseDs.fetchMonthCalls, 1);
    });

    test('MealEntry syncs selectedMonth across months, supports day-1 Copy Prev, and clamps negative input', () async {
      final mealDs = CountingMealDataSource();
      addTearDown(mealDs.dispose);

      mealDs.seed('grp-1', const [
        MealEntry(groupId: 'grp-1', memberId: 'm1', date: '2026-11-30', meals: 3.5),
      ]);

      final now = DateTime(2026, 12, 1);
      final authVm = Get.put(AuthViewModel(repository: AuthRepository()));
      final messVm = Get.put(
        MessViewModel(mealRepository: MealRepository(dataSource: mealDs)),
      );
      await Future<void>.delayed(Duration.zero);
      messVm.members.assignAll(const [Member(id: 'm1', name: 'Alice')]);
      messVm.setMonth('2026-12');

      authVm.currentUser.value = const AuthSessionUser(
        uid: 'mgr-1',
        email: 'mgr@example.com',
        displayName: 'Mgr',
      );
      authVm.activeMembership.value = MembershipModel(
        id: 'mgr-1',
        userId: 'mgr-1',
        groupId: 'grp-1',
        displayName: 'Mgr',
        role: MemberRole.manager,
        status: MembershipStatus.active,
        joinedAt: now,
        updatedAt: now,
      );
      authVm.activeGroup.value = GroupModel(
        id: 'grp-1',
        name: 'Mess',
        managerUid: 'mgr-1',
        createdBy: 'mgr-1',
        createdAt: now,
        updatedAt: now,
      );
      await Future<void>.delayed(Duration.zero);

      final ctrl = Get.put(MealEntryScreenController());
      ctrl.selectDate(DateTime(2026, 12, 1));
      await Future<void>.delayed(Duration.zero);

      // Copy Prev on Dec 1 fetches Nov 30 via single-day query
      await ctrl.copyPreviousDay();
      expect(mealDs.fetchDailyMealsCalls, 1);
      expect(ctrl.valueFor('m1'), 3.5);

      // Negative input is safely clamped to 0
      ctrl.controllerFor('m1').text = '-5';
      expect(ctrl.valueFor('m1'), 0.0);

      // Selecting a date in November switches MessViewModel.selectedMonth
      ctrl.selectDate(DateTime(2026, 11, 30));
      expect(messVm.selectedMonth.value, '2026-11');
    });

    test('ContributionHistory fixes inclusive start-date boundary and paginates full Firestore history', () async {
      final depositDs = CountingDepositDataSource();
      addTearDown(depositDs.dispose);

      depositDs.seed('grp-1', [
        Payment(
          id: 'p_nov',
          groupId: 'grp-1',
          memberId: 'm1',
          month: '2026-11',
          amount: 400,
          depositDate: DateTime(2026, 11, 1), // exact midnight boundary!
        ),
        Payment(
          id: 'p_dec',
          groupId: 'grp-1',
          memberId: 'm1',
          month: '2026-12',
          amount: 600,
          depositDate: DateTime(2026, 12, 1), // exact midnight boundary!
        ),
      ]);

      final now = DateTime(2026, 12, 1);
      final authVm = Get.put(AuthViewModel(repository: AuthRepository()));
      final messVm = Get.put(
        MessViewModel(
          depositRepository: DepositRepository(dataSource: depositDs),
        ),
      );
      await Future<void>.delayed(Duration.zero);
      messVm.members.assignAll(const [Member(id: 'm1', name: 'Alice')]);
      messVm.setMonth('2026-12');

      authVm.currentUser.value = const AuthSessionUser(
        uid: 'mgr-1',
        email: 'mgr@example.com',
        displayName: 'Mgr',
      );
      authVm.activeMembership.value = MembershipModel(
        id: 'mgr-1',
        userId: 'mgr-1',
        groupId: 'grp-1',
        displayName: 'Mgr',
        role: MemberRole.manager,
        status: MembershipStatus.active,
        joinedAt: now,
        updatedAt: now,
      );
      authVm.activeGroup.value = GroupModel(
        id: 'grp-1',
        name: 'Mess',
        managerUid: 'mgr-1',
        createdBy: 'mgr-1',
        createdAt: now,
        updatedAt: now,
      );
      await Future<void>.delayed(Duration.zero);

      final ctrl = Get.put(ContributionHistoryController());
      // Default active month costs 0 extra paginated fetches
      expect(depositDs.fetchPageCalls, 0);
      expect(ctrl.totalContribution, 600.0);

      // Inclusive exact-midnight start date boundary must include p_dec
      ctrl.dateRange.value = DateTimeRange(
        start: DateTime(2026, 12, 1),
        end: DateTime(2026, 12, 1),
      );
      expect(ctrl.filteredContributions.map((p) => p.id), ['p_dec']);

      // Loading all history brings in November deposits via paginated query
      ctrl.clearFilters();
      await ctrl.loadAllHistory();
      expect(depositDs.fetchPageCalls, 1);
      expect(ctrl.filteredContributions.length, 2);
      expect(ctrl.totalContribution, 1000.0);
    });

    test('Categories persist to Firestore settings and reject duplicates and deleting last category', () async {
      final backend = CountingGroupDataSource();
      final groupRepo = GroupRepository(dataSource: backend);
      final roleRepo = RoleRepository(dataSource: backend);
      final now = DateTime(2026, 12, 1);

      final manager = UserModel(
        uid: 'mgr_1',
        displayName: 'Manager',
        email: 'mgr@example.com',
        role: MemberRole.manager,
        createdAt: now,
        updatedAt: now,
      );
      final created = await groupRepo.createGroup(
        creator: manager,
        name: 'Cat Mess',
      );

      final authVm = Get.put(
        AuthViewModel(
          repository: GroupTestAuthRepository(
            sessionUser: const AuthSessionUser(
              uid: 'mgr_1',
              email: 'mgr@example.com',
              displayName: 'Manager',
            ),
            profile: manager.copyWith(
              activeGroupId: created.group.id,
              groupIds: <String>[created.group.id],
            ),
          ),
          roleRepository: roleRepo,
          groupRepository: groupRepo,
        ),
      );
      final messVm = Get.put(MessViewModel());
      await Future<void>.delayed(Duration.zero);

      final catCtrl = Get.put(CategoriesScreenController());
      expect(await catCtrl.addCategoryAsync('Fish & Meat'), isTrue);
      expect(
        backend.settingsByGroupId[created.group.id]?.expenseCategories,
        contains('Fish & Meat'),
      );
      expect(authVm.activeGroupSettings.value?.expenseCategories, contains('Fish & Meat'));

      // Duplicate (case-insensitive) is rejected
      expect(await catCtrl.addCategoryAsync('fish & meat'), isFalse);

      // Delete down to 1 category -> deleting the last remaining category is blocked
      while (messVm.categories.length > 1) {
        expect(await catCtrl.deleteCategoryAsync(0), isTrue);
      }
      expect(await catCtrl.deleteCategoryAsync(0), isFalse);
      expect(messVm.categories.length, 1);
    });

    test('NotesController uses paginated one-time fetch, preserves replies on edit, and clears on sign-out', () async {
      final noticeDs = InMemoryPaginatedNoticeDataSource();
      final notesRepo = NotesRepository(noticeDataSource: noticeDs);
      final now = DateTime(2026, 12, 10, 12, 0);

      // Seed local Hive with an unrelated note to verify zero leak on sign-out
      HiveService.instance.rawNotes = [
        Note(
          id: 'local_only',
          title: 'Local Hive Note',
          content: 'Should not leak after cloud sign-out',
          createdAt: now,
          updatedAt: now,
        ),
      ];

      noticeDs.seed('grp-1', [
        for (int i = 0; i < 25; i++)
          Note(
            id: 'n_$i',
            groupId: 'grp-1',
            title: 'Notice $i',
            content: 'Body $i',
            authorId: 'mgr-1',
            authorName: 'Manager',
            authorRole: 'manager',
            replies: i == 24
                ? [
                    NoticeReply(
                      id: 'r_1',
                      authorId: 'mem-2',
                      authorName: 'Bob',
                      message: 'Noted!',
                      createdAt: now,
                    ),
                  ]
                : const <NoticeReply>[],
            createdAt: now.add(Duration(minutes: i)),
            updatedAt: now.add(Duration(minutes: i)),
          ),
      ]);

      final authVm = Get.put(AuthViewModel(repository: AuthRepository()));
      await Future<void>.delayed(Duration.zero);
      authVm.currentUser.value = const AuthSessionUser(
        uid: 'mgr-1',
        email: 'mgr@example.com',
        displayName: 'Manager',
      );
      authVm.activeMembership.value = MembershipModel(
        id: 'mgr-1',
        userId: 'mgr-1',
        groupId: 'grp-1',
        displayName: 'Manager',
        role: MemberRole.manager,
        status: MembershipStatus.active,
        joinedAt: now,
        updatedAt: now,
      );
      authVm.activeGroup.value = GroupModel(
        id: 'grp-1',
        name: 'Notice Mess',
        managerUid: 'mgr-1',
        createdBy: 'mgr-1',
        createdAt: now,
        updatedAt: now,
      );

      final notesCtrl = Get.put(NotesController(repository: notesRepo));
      await Future<void>.delayed(Duration.zero);

      // Uses paginated one-time fetch (0 real-time listeners!)
      expect(noticeDs.watchCalls, 0);
      expect(noticeDs.fetchPageCalls, 1);
      expect(notesCtrl.notes.length, 20);
      expect(notesCtrl.hasMore.value, isTrue);

      // Load second page -> remaining 5 notices
      await notesCtrl.loadMoreNotices();
      expect(notesCtrl.notes.length, 25);
      expect(notesCtrl.hasMore.value, isFalse);

      // Editing notice uses partial update and preserves concurrent replies
      final target = notesCtrl.notes.firstWhere((n) => n.id == 'n_24');
      await noticeDs.addReply(
        groupId: 'grp-1',
        noticeId: 'n_24',
        reply: NoticeReply(
          id: 'r_concurrent',
          authorId: 'mem-3',
          authorName: 'Carol',
          message: 'Concurrent reply',
          createdAt: now,
        ),
        now: now,
      );
      notesCtrl.prepareEditor(target);
      notesCtrl.titleController.text = 'Updated Headline';
      expect(await notesCtrl.saveAnnouncement(existing: target), isTrue);
      expect(noticeDs.partialUpdateCalls, 1);
      expect(noticeDs.saveCalls, 0);

      // Reload from remote -> both replies are intact
      await notesCtrl.loadNotices(refresh: true);
      final reloaded = notesCtrl.notes.firstWhere((n) => n.id == 'n_24');
      expect(reloaded.title, 'Updated Headline');
      expect(reloaded.replies.length, 2);

      // Clearing activeGroup (sign-out) clears cloud notes without leaking local Hive note
      authVm.activeGroup.value = null;
      await Future<void>.delayed(Duration.zero);
      expect(notesCtrl.notes, isEmpty);
    });
  });
}
