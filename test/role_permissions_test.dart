import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:meal_khata/app.dart';
import 'package:meal_khata/core/permissions/role_permissions.dart';
import 'package:meal_khata/data/local/hive/hive_service.dart';
import 'package:meal_khata/data/models/invitation_model.dart';
import 'package:meal_khata/data/models/membership_model.dart';
import 'package:meal_khata/data/models/mess_models.dart';
import 'package:meal_khata/data/models/user_model.dart';
import 'package:meal_khata/data/repositories/auth_repository.dart';
import 'package:meal_khata/data/repositories/role_repository.dart';
import 'package:meal_khata/features/auth/view_models/auth_view_model.dart';
import 'package:meal_khata/features/mess/bazaar_screen/controller/bazaar_controller.dart';
import 'package:meal_khata/features/mess/categories_screen/controller/categories_screen_controller.dart';
import 'package:meal_khata/features/mess/expense_screen/controller/expense_screen_controller.dart';
import 'package:meal_khata/features/mess/meal_entry_screen/controller/meal_entry_screen_controller.dart';
import 'package:meal_khata/features/mess/members_screen/controller/members_screen_controller.dart';
import 'package:meal_khata/features/mess/payment_screen/controller/payment_screen_controller.dart';
import 'package:meal_khata/features/mess/settings_screen/controller/settings_screen_controller.dart';
import 'package:meal_khata/features/mess/view_models/mess_view_model.dart';

class InMemoryRoleDataSource implements RoleDataSource {
  final Map<String, Map<String, MembershipModel>> membershipsByGroup =
      <String, Map<String, MembershipModel>>{};
  final Map<String, InvitationModel> invitationsById =
      <String, InvitationModel>{};
  final Map<String, int> groupMemberCounts = <String, int>{};

  @override
  bool get isAvailable => true;

  void seedMembership(MembershipModel membership) {
    final groupMap = membershipsByGroup.putIfAbsent(
      membership.groupId,
      () => <String, MembershipModel>{},
    );
    groupMap[membership.userId] = membership;
  }

  @override
  Future<MembershipModel?> fetchMembership(
    String groupId,
    String userId,
  ) async {
    return membershipsByGroup[groupId]?[userId];
  }

  @override
  Future<MembershipModel?> fetchFirstMembershipForUser(
    String userId,
  ) async {
    for (final groupMembers in membershipsByGroup.values) {
      final candidate = groupMembers[userId];
      if (candidate != null && candidate.isActive) {
        return candidate;
      }
    }
    for (final groupMembers in membershipsByGroup.values) {
      final candidate = groupMembers[userId];
      if (candidate != null) {
        return candidate;
      }
    }
    return null;
  }

  @override
  Future<List<MembershipModel>> fetchGroupMembers(String groupId) async {
    return membershipsByGroup[groupId]?.values.toList() ?? <MembershipModel>[];
  }

  @override
  Future<void> saveMembership(
    MembershipModel membership, {
    int memberCountDelta = 0,
  }) async {
    seedMembership(membership);
    if (memberCountDelta != 0) {
      groupMemberCounts[membership.groupId] =
          (groupMemberCounts[membership.groupId] ?? 0) + memberCountDelta;
    }
  }

  @override
  Future<InvitationModel?> fetchInvitation(String invitationId) async {
    return invitationsById[invitationId];
  }

  @override
  Future<List<InvitationModel>> fetchGroupInvitations(String groupId) async {
    return invitationsById.values
        .where((invitation) => invitation.groupId == groupId)
        .toList();
  }

  @override
  Future<void> saveInvitation(InvitationModel invitation) async {
    invitationsById[invitation.id] = invitation;
  }

  @override
  Future<MembershipModel> redeemInvitationAtomically({
    required String codeHash,
    required UserModel redeemingUser,
    required DateTime now,
  }) async {
    final invitation = invitationsById[codeHash];
    RoleRepository.validateInvitationForRedemption(
      invitation: invitation,
      redeemingUser: redeemingUser,
      now: now,
    );
    final valid = invitation!;
    final existing = membershipsByGroup[valid.groupId]?[redeemingUser.uid];
    if (existing != null && (existing.isActive || existing.isPending)) {
      throw const RoleAuthorizationException(
        code: 'already-member',
        message: 'You already have a membership record in this group.',
      );
    }
    invitationsById[codeHash] = valid.copyWith(
      status: InvitationStatus.redeemed,
      redeemedByUid: redeemingUser.uid,
      redeemedByName: redeemingUser.displayName,
      redeemedAt: now,
    );
    final membership = MembershipModel(
      id: redeemingUser.uid,
      groupId: valid.groupId,
      userId: redeemingUser.uid,
      displayName: redeemingUser.displayName,
      email: redeemingUser.email,
      role: MemberRole.member,
      status: valid.requiresApproval
          ? MembershipStatus.pending
          : MembershipStatus.active,
      invitedBy: valid.createdBy,
      invitationId: valid.id,
      joinedAt: now,
      updatedAt: now,
    );
    seedMembership(membership);
    return membership;
  }
}

class StubAuthRepository extends AuthRepository {
  StubAuthRepository({
    AuthSessionUser? sessionUser,
    UserModel? profile,
  }) : _sessionUser = sessionUser,
       _profile = profile;

  final AuthSessionUser? _sessionUser;
  final UserModel? _profile;

  @override
  AuthSessionUser? get currentUser => _sessionUser;

  @override
  Stream<AuthSessionUser?> authStateChanges() =>
      Stream<AuthSessionUser?>.value(_sessionUser);

  @override
  Future<UserModel?> getUserProfile(String uid) async =>
      _profile?.uid == uid ? _profile : null;
}

UserModel _makeUser({
  required String uid,
  required String name,
  required String email,
  MemberRole role = MemberRole.member,
  String? activeGroupId,
}) {
  final now = DateTime.now();
  return UserModel(
    uid: uid,
    displayName: name,
    email: email,
    role: role,
    activeGroupId: activeGroupId,
    groupIds: activeGroupId == null ? const <String>[] : <String>[activeGroupId],
    createdAt: now,
    updatedAt: now,
  );
}

MembershipModel _makeMembership({
  required String groupId,
  required String userId,
  required String name,
  required MemberRole role,
  MembershipStatus status = MembershipStatus.active,
}) {
  final now = DateTime.now();
  return MembershipModel(
    id: userId,
    groupId: groupId,
    userId: userId,
    displayName: name,
    role: role,
    status: status,
    joinedAt: now,
    updatedAt: now,
  );
}

Widget _buildTestableMessApp() {
  return MediaQuery(
    data: const MediaQueryData(textScaler: TextScaler.linear(0.82)),
    child: const MessApp(),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final Directory tempDir = await Directory.systemTemp.createTemp(
      'meal_khata_rbac_test',
    );
    Hive.init(tempDir.path);
    await HiveService.instance.init();
  });

  tearDown(() async {
    await EasyLoading.dismiss(animation: false);
    Get.reset();
  });

  group('RolePermissionService Policy Matrix', () {
    test('denies all permissions to unauthenticated users', () {
      for (final permission in AppPermission.values) {
        expect(
          RolePermissionService.hasPermission(
            isAuthenticated: false,
            role: MemberRole.manager,
            permission: permission,
          ),
          isFalse,
          reason: 'Unauthenticated user must not get $permission',
        );
      }
      expect(
        RolePermissionService.canAccessGroup(
          isAuthenticated: false,
          targetGroupId: 'group_a',
          membership: _makeMembership(
            groupId: 'group_a',
            userId: 'u1',
            name: 'Mgr',
            role: MemberRole.manager,
          ),
        ),
        isFalse,
      );
    });

    test('grants Manager full permissions and restricts Member to read/report permissions', () {
      for (final permission in AppPermission.values) {
        expect(
          RolePermissionService.hasPermission(
            isAuthenticated: true,
            role: MemberRole.manager,
            permission: permission,
            membershipStatus: MembershipStatus.active,
          ),
          isTrue,
        );
      }

      expect(
        RolePermissionService.hasPermission(
          isAuthenticated: true,
          role: MemberRole.member,
          permission: AppPermission.viewGroupData,
          membershipStatus: MembershipStatus.active,
        ),
        isTrue,
      );
      expect(
        RolePermissionService.hasPermission(
          isAuthenticated: true,
          role: MemberRole.member,
          permission: AppPermission.viewReports,
          membershipStatus: MembershipStatus.active,
        ),
        isTrue,
      );

      const protectedPermissions = <AppPermission>[
        AppPermission.manageMeals,
        AppPermission.manageDeposits,
        AppPermission.manageExpenses,
        AppPermission.manageBazaar,
        AppPermission.manageMembers,
        AppPermission.approveMembershipRequests,
        AppPermission.manageInvitations,
        AppPermission.manageCategories,
        AppPermission.exportBackup,
        AppPermission.restoreOrWipeData,
      ];

      for (final permission in protectedPermissions) {
        expect(
          RolePermissionService.hasPermission(
            isAuthenticated: true,
            role: MemberRole.member,
            permission: permission,
            membershipStatus: MembershipStatus.active,
          ),
          isFalse,
          reason: 'Member must be denied $permission',
        );
      }
    });

    test('denies group access when membership is pending, inactive, or belongs to another group', () {
      final pendingManager = _makeMembership(
        groupId: 'group_a',
        userId: 'u1',
        name: 'Pending User',
        role: MemberRole.manager,
        status: MembershipStatus.pending,
      );

      expect(
        RolePermissionService.hasPermission(
          isAuthenticated: true,
          role: pendingManager.role,
          permission: AppPermission.viewGroupData,
          membershipStatus: pendingManager.status,
        ),
        isFalse,
      );

      final groupAMember = _makeMembership(
        groupId: 'group_a',
        userId: 'u2',
        name: 'Alice',
        role: MemberRole.member,
      );

      expect(
        RolePermissionService.canAccessGroup(
          isAuthenticated: true,
          targetGroupId: 'group_b',
          membership: groupAMember,
        ),
        isFalse,
      );
    });
  });

  group('RoleRepository Authorization & Group Isolation', () {
    test('blocks Member from promoting themselves, changing roles, approving requests, or creating invitations', () async {
      final dataSource = InMemoryRoleDataSource();
      final roleRepo = RoleRepository(dataSource: dataSource);

      final manager = _makeUser(
        uid: 'mgr_1',
        name: 'Manager One',
        email: 'mgr@example.com',
        activeGroupId: 'group_1',
      );
      final member = _makeUser(
        uid: 'mem_1',
        name: 'Member One',
        email: 'mem@example.com',
        activeGroupId: 'group_1',
      );
      final outsider = _makeUser(
        uid: 'req_1',
        name: 'Applicant',
        email: 'applicant@example.com',
      );

      dataSource.seedMembership(
        _makeMembership(
          groupId: 'group_1',
          userId: manager.uid,
          name: manager.displayName,
          role: MemberRole.manager,
        ),
      );
      dataSource.seedMembership(
        _makeMembership(
          groupId: 'group_1',
          userId: member.uid,
          name: member.displayName,
          role: MemberRole.member,
        ),
      );

      // Seed pending request via invitation redemption
      final inviteForApplicant = await roleRepo.generateInvitationCode(
        groupId: 'group_1',
        groupName: 'Mess One',
        manager: manager,
        requiresApproval: true,
      );
      final pending = await roleRepo.redeemInvitationCode(
        rawCode: inviteForApplicant.plainTextCode,
        redeemingUser: outsider,
      );
      expect(pending.role, MemberRole.member);
      expect(pending.status, MembershipStatus.pending);

      // Pending user cannot read group members before approval
      await expectLater(
        () => roleRepo.getGroupMembers(
          groupId: 'group_1',
          requesterUid: outsider.uid,
        ),
        throwsA(isA<RoleAuthorizationException>()),
      );

      // Member cannot promote themselves to Manager
      await expectLater(
        () => roleRepo.updateMemberRole(
          groupId: 'group_1',
          managerUid: member.uid,
          targetUserId: member.uid,
          newRole: MemberRole.manager,
        ),
        throwsA(isA<RoleAuthorizationException>()),
      );

      // Member cannot demote Manager
      await expectLater(
        () => roleRepo.updateMemberRole(
          groupId: 'group_1',
          managerUid: member.uid,
          targetUserId: manager.uid,
          newRole: MemberRole.member,
        ),
        throwsA(isA<RoleAuthorizationException>()),
      );

      // Member cannot approve membership request
      await expectLater(
        () => roleRepo.approveMembershipRequest(
          groupId: 'group_1',
          managerUid: member.uid,
          targetUserId: outsider.uid,
        ),
        throwsA(isA<RoleAuthorizationException>()),
      );

      // Member cannot generate invitations
      await expectLater(
        () => roleRepo.generateInvitationCode(
          groupId: 'group_1',
          groupName: 'Mess One',
          manager: member,
        ),
        throwsA(isA<RoleAuthorizationException>()),
      );

      // Authorized Manager CAN approve request and create/accept invitations
      final approved = await roleRepo.approveMembershipRequest(
        groupId: 'group_1',
        managerUid: manager.uid,
        targetUserId: outsider.uid,
      );
      expect(approved.isActive, isTrue);
      expect(approved.role, MemberRole.member);

      // Sole Manager cannot demote themselves leaving 0 Managers
      await expectLater(
        () => roleRepo.updateMemberRole(
          groupId: 'group_1',
          managerUid: manager.uid,
          targetUserId: manager.uid,
          newRole: MemberRole.member,
        ),
        throwsA(isA<RoleAuthorizationException>()),
      );
    });

    test('blocks Manager of Group A from reading or modifying Group B and blocks wrong user accepting invitation', () async {
      final dataSource = InMemoryRoleDataSource();
      final roleRepo = RoleRepository(dataSource: dataSource);

      final managerA = _makeUser(
        uid: 'mgr_a',
        name: 'Manager A',
        email: 'mgra@example.com',
        activeGroupId: 'group_a',
      );
      final managerB = _makeUser(
        uid: 'mgr_b',
        name: 'Manager B',
        email: 'mgrb@example.com',
        activeGroupId: 'group_b',
      );
      final memberB = _makeUser(
        uid: 'mem_b',
        name: 'Member B',
        email: 'memb@example.com',
        activeGroupId: 'group_b',
      );
      final wrongUser = _makeUser(
        uid: 'intruder',
        name: 'Intruder',
        email: 'intruder@example.com',
      );
      final invitedUser = _makeUser(
        uid: 'invited_1',
        name: 'Invited Member',
        email: 'invited@example.com',
      );

      dataSource.seedMembership(
        _makeMembership(
          groupId: 'group_a',
          userId: managerA.uid,
          name: managerA.displayName,
          role: MemberRole.manager,
        ),
      );
      dataSource.seedMembership(
        _makeMembership(
          groupId: 'group_b',
          userId: managerB.uid,
          name: managerB.displayName,
          role: MemberRole.manager,
        ),
      );
      dataSource.seedMembership(
        _makeMembership(
          groupId: 'group_b',
          userId: memberB.uid,
          name: memberB.displayName,
          role: MemberRole.member,
        ),
      );

      // Manager A cannot read Group B members
      await expectLater(
        () => roleRepo.getGroupMembers(
          groupId: 'group_b',
          requesterUid: managerA.uid,
        ),
        throwsA(isA<RoleAuthorizationException>()),
      );

      // Manager A cannot change roles in Group B
      await expectLater(
        () => roleRepo.updateMemberRole(
          groupId: 'group_b',
          managerUid: managerA.uid,
          targetUserId: memberB.uid,
          newRole: MemberRole.manager,
        ),
        throwsA(isA<RoleAuthorizationException>()),
      );

      // Manager B generates email-restricted invitation for invited@example.com
      final generated = await roleRepo.generateInvitationCode(
        groupId: 'group_b',
        groupName: 'Group B Mess',
        manager: managerB,
        inviteeEmail: 'invited@example.com',
        requiresApproval: false,
      );

      // Manager A cannot revoke Group B invitation
      await expectLater(
        () => roleRepo.revokeInvitation(
          invitationId: generated.invitation.id,
          managerUid: managerA.uid,
        ),
        throwsA(isA<RoleAuthorizationException>()),
      );

      // Wrong user cannot redeem invitation restricted to invited@example.com
      await expectLater(
        () => roleRepo.redeemInvitationCode(
          rawCode: generated.plainTextCode,
          redeemingUser: wrongUser,
        ),
        throwsA(isA<RoleAuthorizationException>()),
      );

      // Targeted user succeeds and joins Group B as active Member
      final joined = await roleRepo.redeemInvitationCode(
        rawCode: generated.plainTextCode,
        redeemingUser: invitedUser,
      );
      expect(joined.groupId, 'group_b');
      expect(joined.role, MemberRole.member);
      expect(joined.isActive, isTrue);
    });
  });

  group('Controller & UI Protection Against Unauthorized Member Writes', () {
    test('Member controller calls cannot modify meals, expenses, payments, members, categories, bazaar, or wipe data', () async {
      final messVm = Get.put(MessViewModel());
      messVm.wipeAllData();
      messVm.addMember('Existing Member');
      final seededMemberId = messVm.members.first.id;
      messVm.addExpense(
        Expense(
          id: 'exp_1',
          date: '${messVm.selectedMonth.value}-05',
          amount: 500,
          category: 'Groceries',
          memberId: seededMemberId,
        ),
      );
      messVm.addPayment(
        Payment(
          id: '1735470000000',
          memberId: seededMemberId,
          month: messVm.selectedMonth.value,
          amount: 1000,
        ),
      );
      messVm.addShoppingItem('Rice', '5 kg');
      final shoppingItemId = messVm.shoppingList.first.id;

      final memberUser = _makeUser(
        uid: 'uid_member',
        name: 'Regular Member',
        email: 'member@example.com',
        role: MemberRole.member,
      );
      final authVm = Get.put(
        AuthViewModel(
          repository: StubAuthRepository(
            sessionUser: const AuthSessionUser(
              uid: 'uid_member',
              email: 'member@example.com',
              displayName: 'Regular Member',
            ),
            profile: memberUser,
          ),
          roleRepository: RoleRepository(dataSource: InMemoryRoleDataSource()),
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(authVm.isMember, isTrue);
      expect(authVm.isManager, isFalse);

      // Attempt unauthorized writes across every feature controller
      final mealCtrl = Get.put(MealEntryScreenController());
      mealCtrl.controllerFor(seededMemberId).text = '3';
      mealCtrl.saveMeals();
      expect(messVm.mealEntries, isEmpty);

      final expenseCtrl = Get.put(ExpenseScreenController());
      expenseCtrl.deleteExpense('exp_1');
      expect(messVm.expenses.length, 1);

      final paymentCtrl = Get.put(PaymentScreenController());
      paymentCtrl.addPayment(
        Payment(
          id: '1735470009999',
          memberId: seededMemberId,
          month: messVm.selectedMonth.value,
          amount: 500,
        ),
      );
      paymentCtrl.deletePayment('1735470000000');
      expect(messVm.payments.length, 1);

      final membersCtrl = Get.put(MembersScreenController());
      membersCtrl.addMember('Unauthorized Person');
      membersCtrl.deleteMember(seededMemberId);
      expect(messVm.members.length, 1);

      final categoriesCtrl = Get.put(CategoriesScreenController());
      final initialCategoriesCount = messVm.categories.length;
      categoriesCtrl.addCategory('Illegal Category');
      categoriesCtrl.deleteCategory(0);
      expect(messVm.categories.length, initialCategoriesCount);

      final bazaarCtrl = Get.put(BazaarController());
      bazaarCtrl.addShoppingItem('Oil', '2 L');
      bazaarCtrl.deleteShoppingItem(shoppingItemId);
      expect(messVm.shoppingList.length, 1);

      final settingsCtrl = Get.put(SettingsScreenController());
      settingsCtrl.wipeAllData();
      expect(messVm.members.length, 1);
      expect(messVm.expenses.length, 1);
      expect(messVm.payments.length, 1);
    });

    testWidgets('Member UI hides Manager-only write controls while Manager UI shows full controls', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final messVm = Get.put(MessViewModel(), permanent: true);
      messVm.wipeAllData();
      messVm.addMember('Sakib');

      // 1. Launch as approved active Member
      final roleStore = InMemoryRoleDataSource();
      roleStore.seedMembership(
        _makeMembership(
          groupId: 'group_1',
          userId: 'uid_mem_ui',
          name: 'Sakib Member',
          role: MemberRole.member,
          status: MembershipStatus.active,
        ),
      );
      final memberProfile = _makeUser(
        uid: 'uid_mem_ui',
        name: 'Sakib Member',
        email: 'sakib@example.com',
        role: MemberRole.member,
        activeGroupId: 'group_1',
      );
      Get.put(
        AuthViewModel(
          repository: StubAuthRepository(
            sessionUser: const AuthSessionUser(
              uid: 'uid_mem_ui',
              email: 'sakib@example.com',
              displayName: 'Sakib Member',
            ),
            profile: memberProfile,
          ),
          roleRepository: RoleRepository(dataSource: roleStore),
        ),
        permanent: true,
      );

      await tester.pumpWidget(_buildTestableMessApp());
      await tester.pumpAndSettle();

      // Member can view Dashboard
      expect(find.text('Member Breakdown'), findsOneWidget);

      // Meals tab: Save Meals button hidden for Member
      await tester.tap(find.text('Meals'));
      await tester.pumpAndSettle();
      expect(find.text('Save Meals'), findsNothing);

      // Expenses tab: Add FAB hidden for Member
      await tester.tap(find.text('Expenses'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(FloatingActionButton, 'Add'), findsNothing);

      // Settings: shows Member badge and hides Wipe All Data
      await tester.tap(find.text('Menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('Member'), findsOneWidget);
      expect(find.text('Wipe All Data'), findsNothing);
    });

    testWidgets('Provisioned Manager UI displays Manager badge and full write controls', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final messVm = Get.put(MessViewModel(), permanent: true);
      messVm.wipeAllData();
      messVm.addMember('Shahria');

      final managerProfile = _makeUser(
        uid: 'uid_mgr_ui',
        name: 'Shahria Manager',
        email: 'manager@example.com',
        role: MemberRole.manager,
      );
      Get.put(
        AuthViewModel(
          repository: StubAuthRepository(
            sessionUser: const AuthSessionUser(
              uid: 'uid_mgr_ui',
              email: 'manager@example.com',
              displayName: 'Shahria Manager',
            ),
            profile: managerProfile,
          ),
          roleRepository: RoleRepository(dataSource: InMemoryRoleDataSource()),
        ),
        permanent: true,
      );

      await tester.pumpWidget(_buildTestableMessApp());
      await tester.pumpAndSettle();

      // Meals tab: Save Meals button visible for Manager
      await tester.tap(find.text('Meals'));
      await tester.pumpAndSettle();
      expect(find.text('Save Meals'), findsOneWidget);

      // Expenses tab: Add FAB visible for Manager
      await tester.tap(find.text('Expenses'));
      await tester.pumpAndSettle();
      expect(find.text('Add'), findsOneWidget);

      // Settings: shows Manager badge and Wipe All Data
      await tester.tap(find.text('Menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('Manager'), findsOneWidget);
      expect(find.text('Wipe All Data'), findsOneWidget);
    });
  });
}
