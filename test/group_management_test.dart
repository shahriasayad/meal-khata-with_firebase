import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:meal_khata/app.dart';
import 'package:meal_khata/data/local/hive/hive_service.dart';
import 'package:meal_khata/data/models/group_model.dart';
import 'package:meal_khata/data/models/invitation_model.dart';
import 'package:meal_khata/data/models/membership_model.dart';
import 'package:meal_khata/data/models/user_model.dart';
import 'package:meal_khata/data/repositories/auth_repository.dart';
import 'package:meal_khata/data/repositories/group_repository.dart';
import 'package:meal_khata/data/repositories/role_repository.dart';
import 'package:meal_khata/features/auth/view_models/auth_view_model.dart';
import 'package:meal_khata/features/mess/view_models/mess_view_model.dart';

class InMemoryGroupBackend implements GroupDataSource, RoleDataSource {
  final Map<String, GroupModel> groupsById = <String, GroupModel>{};
  final Map<String, GroupSettingsModel> settingsByGroupId =
      <String, GroupSettingsModel>{};
  final Map<String, Map<String, MembershipModel>> membershipsByGroup =
      <String, Map<String, MembershipModel>>{};
  final Map<String, InvitationModel> invitationsById =
      <String, InvitationModel>{};
  final Map<String, String> userActiveGroupByUid = <String, String>{};
  final Map<String, Set<String>> userGroupIdsByUid = <String, Set<String>>{};

  int _groupCounter = 1;

  @override
  bool get isAvailable => true;

  @override
  String generateGroupId() => 'grp_auto_${_groupCounter++}';

  @override
  Future<GroupModel?> fetchGroup(String groupId) async => groupsById[groupId];

  @override
  Future<GroupSettingsModel?> fetchGroupSettings(String groupId) async =>
      settingsByGroupId[groupId];

  @override
  Future<MembershipModel?> fetchMembership(
    String groupId,
    String userId,
  ) async {
    return membershipsByGroup[groupId]?[userId];
  }

  @override
  Stream<MembershipModel?> watchMembership(String groupId, String userId) =>
      const Stream<MembershipModel?>.empty();

  @override
  Future<ManagerTransferResult> transferManagerAtomically({
    required String groupId,
    required String currentManagerUid,
    required String targetUserId,
    required DateTime now,
  }) async {
    final group = groupsById[groupId];
    final currentMember = membershipsByGroup[groupId]?[currentManagerUid];
    final targetMember = membershipsByGroup[groupId]?[targetUserId];
    final hasAccount =
        targetMember?.email != null && targetMember!.email!.trim().isNotEmpty;

    RoleRepository.validateManagerTransfer(
      group: group,
      currentManagerUid: currentManagerUid,
      currentMember: currentMember,
      targetUserId: targetUserId,
      targetMember: targetMember,
      targetHasAccount: hasAccount,
    );

    final updatedGroup = group!.copyWith(
      managerUid: targetUserId,
      updatedAt: now,
    );
    final previousManager = currentMember!.copyWith(
      role: MemberRole.member,
      updatedAt: now,
    );
    final newManager = targetMember!.copyWith(
      role: MemberRole.manager,
      updatedAt: now,
    );

    groupsById[groupId] = updatedGroup;
    membershipsByGroup[groupId]![currentManagerUid] = previousManager;
    membershipsByGroup[groupId]![targetUserId] = newManager;

    return ManagerTransferResult(
      updatedGroup: updatedGroup,
      previousManagerMembership: previousManager,
      newManagerMembership: newManager,
    );
  }

  @override
  Future<List<MembershipModel>> fetchActiveMembershipsForUser(
    String userId,
  ) async {
    final result = <MembershipModel>[];
    for (final groupMembers in membershipsByGroup.values) {
      final candidate = groupMembers[userId];
      if (candidate != null && candidate.isActive) {
        result.add(candidate);
      }
    }
    return result;
  }

  @override
  Future<MembershipModel?> fetchFirstMembershipForUser(
    String userId,
  ) async {
    final list = await fetchActiveMembershipsForUser(userId);
    return list.isEmpty ? null : list.first;
  }

  @override
  Future<List<MembershipModel>> fetchGroupMembers(String groupId) async {
    return membershipsByGroup[groupId]?.values.toList() ?? <MembershipModel>[];
  }

  @override
  Future<void> commitCreateGroup({
    required GroupModel group,
    required MembershipModel founderMembership,
    required GroupSettingsModel settings,
  }) async {
    groupsById[group.id] = group;
    settingsByGroupId[group.id] = settings;
    final groupMembers = membershipsByGroup.putIfAbsent(
      group.id,
      () => <String, MembershipModel>{},
    );
    groupMembers[founderMembership.userId] = founderMembership;
    userActiveGroupByUid[founderMembership.userId] = group.id;
    userGroupIdsByUid
        .putIfAbsent(founderMembership.userId, () => <String>{})
        .add(group.id);
  }

  @override
  Future<void> saveGroup(GroupModel group) async {
    groupsById[group.id] = group;
  }

  @override
  Future<void> saveGroupSettings(GroupSettingsModel settings) async {
    settingsByGroupId[settings.groupId] = settings;
  }

  @override
  Future<void> commitAddMember({
    required MembershipModel membership,
    required bool incrementMemberCount,
  }) async {
    final groupMembers = membershipsByGroup.putIfAbsent(
      membership.groupId,
      () => <String, MembershipModel>{},
    );
    groupMembers[membership.userId] = membership;
    if (incrementMemberCount && groupsById.containsKey(membership.groupId)) {
      final existing = groupsById[membership.groupId]!;
      groupsById[membership.groupId] = existing.copyWith(
        memberCount: existing.memberCount + 1,
      );
    }
  }

  @override
  Future<void> updateUserActiveGroup({
    required String uid,
    required String groupId,
  }) async {
    userActiveGroupByUid[uid] = groupId;
    userGroupIdsByUid.putIfAbsent(uid, () => <String>{}).add(groupId);
  }

  @override
  Future<void> saveMembership(
    MembershipModel membership, {
    int memberCountDelta = 0,
  }) async {
    final groupMembers = membershipsByGroup.putIfAbsent(
      membership.groupId,
      () => <String, MembershipModel>{},
    );
    groupMembers[membership.userId] = membership;
    if (memberCountDelta != 0 && groupsById.containsKey(membership.groupId)) {
      final existing = groupsById[membership.groupId]!;
      groupsById[membership.groupId] = existing.copyWith(
        memberCount: existing.memberCount + memberCountDelta,
      );
    }
  }

  @override
  Future<InvitationModel?> fetchInvitation(String invitationId) async =>
      invitationsById[invitationId];

  @override
  Future<List<InvitationModel>> fetchGroupInvitations(String groupId) async =>
      invitationsById.values.where((i) => i.groupId == groupId).toList();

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
    await commitAddMember(
      membership: membership,
      incrementMemberCount: !valid.requiresApproval,
    );
    await updateUserActiveGroup(
      uid: redeemingUser.uid,
      groupId: valid.groupId,
    );
    return membership;
  }
}

class GroupTestAuthRepository extends AuthRepository {
  GroupTestAuthRepository({
    required AuthSessionUser sessionUser,
    required UserModel profile,
  }) : _sessionUser = sessionUser,
       _profile = profile;

  final AuthSessionUser _sessionUser;
  final UserModel _profile;

  @override
  AuthSessionUser? get currentUser => _sessionUser;

  @override
  Stream<AuthSessionUser?> authStateChanges() =>
      Stream<AuthSessionUser?>.value(_sessionUser);

  @override
  Future<UserModel?> getUserProfile(String uid) async =>
      _profile.uid == uid ? _profile : null;
}

UserModel _buildUser({
  required String uid,
  required String name,
  required String email,
  MemberRole role = MemberRole.member,
  String? activeGroupId,
  List<String> groupIds = const <String>[],
}) {
  final now = DateTime.now();
  return UserModel(
    uid: uid,
    displayName: name,
    email: email,
    role: role,
    activeGroupId: activeGroupId,
    groupIds: groupIds,
    createdAt: now,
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
      'meal_khata_group_test',
    );
    Hive.init(tempDir.path);
    await HiveService.instance.init();
  });

  tearDown(() async {
    await EasyLoading.dismiss(animation: false);
    Get.reset();
  });

  group('GroupRepository Creation, Membership, Settings & Security', () {
    test('authorized Manager creates group with generated ID, founder membership, and settings; Member is blocked', () async {
      final backend = InMemoryGroupBackend();
      final groupRepo = GroupRepository(dataSource: backend);

      final manager = _buildUser(
        uid: 'mgr_1',
        name: 'Shahria Manager',
        email: 'manager@example.com',
        role: MemberRole.manager,
      );
      final member = _buildUser(
        uid: 'mem_1',
        name: 'Regular Member',
        email: 'member@example.com',
        role: MemberRole.member,
      );

      // Member cannot create a group
      await expectLater(
        () => groupRepo.createGroup(creator: member, name: 'Illegal Group'),
        throwsA(isA<RoleAuthorizationException>()),
      );

      // Authorized Manager creates group
      final created = await groupRepo.createGroup(
        creator: manager,
        name: 'Green View Mess',
        currencySymbol: '৳',
      );

      expect(created.group.id, 'grp_auto_1');
      expect(created.group.name, 'Green View Mess');
      expect(created.group.managerUid, manager.uid);
      expect(created.group.createdBy, manager.uid);
      expect(created.group.status, GroupStatus.active);
      expect(created.group.memberCount, 1);

      expect(created.founderMembership.groupId, created.group.id);
      expect(created.founderMembership.userId, manager.uid);
      expect(created.founderMembership.role, MemberRole.manager);
      expect(created.founderMembership.isActive, isTrue);

      expect(created.settings.groupId, created.group.id);
      expect(created.settings.currencySymbol, '৳');
      expect(created.settings.expenseCategories, isNotEmpty);
      expect(backend.userActiveGroupByUid[manager.uid], created.group.id);
    });

    test('Manager manages multiple Members, enforces group isolation, and protects group ownership', () async {
      final backend = InMemoryGroupBackend();
      final groupRepo = GroupRepository(dataSource: backend);
      final roleRepo = RoleRepository(dataSource: backend);

      final manager = _buildUser(
        uid: 'mgr_1',
        name: 'Manager One',
        email: 'mgr@example.com',
        role: MemberRole.manager,
      );
      final memberOne = _buildUser(
        uid: 'mem_1',
        name: 'Member One',
        email: 'm1@example.com',
      );
      final memberTwo = _buildUser(
        uid: 'mem_2',
        name: 'Member Two',
        email: 'm2@example.com',
      );
      final outsider = _buildUser(
        uid: 'outsider_1',
        name: 'Outsider',
        email: 'out@example.com',
      );

      final created = await groupRepo.createGroup(
        creator: manager,
        name: 'Uttara Mess',
      );
      final groupId = created.group.id;

      // Manager adds multiple members identified by Firebase Auth UID
      await groupRepo.addMemberToGroup(
        groupId: groupId,
        managerUid: manager.uid,
        targetUid: memberOne.uid,
        displayName: memberOne.displayName,
        email: memberOne.email,
      );
      await groupRepo.addMemberToGroup(
        groupId: groupId,
        managerUid: manager.uid,
        targetUid: memberTwo.uid,
        displayName: memberTwo.displayName,
        email: memberTwo.email,
      );

      final updatedGroup = await groupRepo.getGroup(
        groupId: groupId,
        requesterUid: manager.uid,
      );
      expect(updatedGroup?.memberCount, 3);

      final allMembers = await roleRepo.getGroupMembers(
        groupId: groupId,
        requesterUid: memberOne.uid,
      );
      expect(allMembers.length, 3);

      // Authorized Member can read group & settings
      final memberReadSettings = await groupRepo.getGroupSettings(
        groupId: groupId,
        requesterUid: memberOne.uid,
      );
      expect(memberReadSettings?.currencySymbol, '৳');

      // Member cannot update group metadata, settings, or add members
      await expectLater(
        () => groupRepo.updateGroup(
          groupId: groupId,
          managerUid: memberOne.uid,
          name: 'Hijacked Name',
        ),
        throwsA(isA<RoleAuthorizationException>()),
      );
      await expectLater(
        () => groupRepo.updateGroupSettings(
          groupId: groupId,
          managerUid: memberOne.uid,
          currencySymbol: '\$',
        ),
        throwsA(isA<RoleAuthorizationException>()),
      );
      await expectLater(
        () => groupRepo.addMemberToGroup(
          groupId: groupId,
          managerUid: memberOne.uid,
          targetUid: outsider.uid,
          displayName: outsider.displayName,
        ),
        throwsA(isA<RoleAuthorizationException>()),
      );

      // Outsider cannot read group, settings, or switch into group
      await expectLater(
        () => groupRepo.getGroup(groupId: groupId, requesterUid: outsider.uid),
        throwsA(isA<RoleAuthorizationException>()),
      );
      await expectLater(
        () => groupRepo.getGroupSettings(
          groupId: groupId,
          requesterUid: outsider.uid,
        ),
        throwsA(isA<RoleAuthorizationException>()),
      );
      await expectLater(
        () => groupRepo.switchActiveGroup(uid: outsider.uid, groupId: groupId),
        throwsA(isA<RoleAuthorizationException>()),
      );

      // Manager updates preserve original managerUid & createdBy ownership
      final renamed = await groupRepo.updateGroup(
        groupId: groupId,
        managerUid: manager.uid,
        name: 'Uttara Sector 7 Mess',
      );
      expect(renamed.name, 'Uttara Sector 7 Mess');
      expect(renamed.managerUid, manager.uid);
      expect(renamed.createdBy, manager.uid);
    });

    test('supports multiple groups and switches active group context cleanly', () async {
      final backend = InMemoryGroupBackend();
      final groupRepo = GroupRepository(dataSource: backend);

      final manager = _buildUser(
        uid: 'mgr_multi',
        name: 'Multi Manager',
        email: 'multi@example.com',
        role: MemberRole.manager,
      );

      final first = await groupRepo.createGroup(
        creator: manager,
        name: 'Mess Alpha',
        currencySymbol: '৳',
      );
      final second = await groupRepo.createGroup(
        creator: manager,
        name: 'Mess Beta',
        currencySymbol: '\$',
      );

      final groups = await groupRepo.getUserGroups(user: manager);
      expect(groups.length, 2);
      expect(groups.map((g) => g.name), containsAll(<String>['Mess Alpha', 'Mess Beta']));

      final switched = await groupRepo.switchActiveGroup(
        uid: manager.uid,
        groupId: first.group.id,
      );
      expect(switched.id, first.group.id);
      expect(backend.userActiveGroupByUid[manager.uid], first.group.id);

      final secondSettings = await groupRepo.getGroupSettings(
        groupId: second.group.id,
        requesterUid: manager.uid,
      );
      expect(secondSettings?.currencySymbol, '\$');
    });

    test('atomic Manager role transfer hands ownership to active registered member and enforces all security invariants', () async {
      final backend = InMemoryGroupBackend();
      final groupRepo = GroupRepository(dataSource: backend);
      final roleRepo = RoleRepository(dataSource: backend);

      final manager = _buildUser(
        uid: 'mgr_owner',
        name: 'Original Manager',
        email: 'owner@example.com',
        role: MemberRole.manager,
      );
      final created = await groupRepo.createGroup(
        creator: manager,
        name: 'Room 702',
      );
      final groupId = created.group.id;

      // Active registered member (has account email)
      await groupRepo.addMemberToGroup(
        groupId: groupId,
        managerUid: manager.uid,
        targetUid: 'mem_registered',
        displayName: 'Registered Member',
        email: 'registered@example.com',
      );

      // Manual roster-only member (no email / no Firebase Auth account)
      await groupRepo.addMemberToGroup(
        groupId: groupId,
        managerUid: manager.uid,
        targetUid: 'mem_manual',
        displayName: 'Offline Roster Member',
      );

      // Pending member
      final now = DateTime.now();
      await backend.saveMembership(
        MembershipModel(
          id: 'mem_pending',
          groupId: groupId,
          userId: 'mem_pending',
          displayName: 'Pending Member',
          email: 'pending@example.com',
          role: MemberRole.member,
          status: MembershipStatus.pending,
          joinedAt: now,
          updatedAt: now,
        ),
      );

      // 1. Blocks transfer to self
      await expectLater(
        () => roleRepo.transferManagerRole(
          groupId: groupId,
          currentManagerUid: manager.uid,
          targetUserId: manager.uid,
        ),
        throwsA(
          isA<RoleAuthorizationException>().having(
            (e) => e.code,
            'code',
            'cannot-transfer-to-self',
          ),
        ),
      );

      // 2. Blocks transfer to manual-only member without registered account
      await expectLater(
        () => roleRepo.transferManagerRole(
          groupId: groupId,
          currentManagerUid: manager.uid,
          targetUserId: 'mem_manual',
        ),
        throwsA(
          isA<RoleAuthorizationException>().having(
            (e) => e.code,
            'code',
            'unregistered-member',
          ),
        ),
      );

      // 3. Blocks transfer to pending member
      await expectLater(
        () => roleRepo.transferManagerRole(
          groupId: groupId,
          currentManagerUid: manager.uid,
          targetUserId: 'mem_pending',
        ),
        throwsA(
          isA<RoleAuthorizationException>().having(
            (e) => e.code,
            'code',
            'invalid-target',
          ),
        ),
      );

      // 4. Blocks transfer attempted by regular Member
      await expectLater(
        () => roleRepo.transferManagerRole(
          groupId: groupId,
          currentManagerUid: 'mem_registered',
          targetUserId: manager.uid,
        ),
        throwsA(
          isA<RoleAuthorizationException>().having(
            (e) => e.code,
            'code',
            'permission-denied',
          ),
        ),
      );

      // 5. Succeeds atomically for active registered member
      final result = await roleRepo.transferManagerRole(
        groupId: groupId,
        currentManagerUid: manager.uid,
        targetUserId: 'mem_registered',
      );

      expect(result.updatedGroup?.managerUid, 'mem_registered');
      expect(result.newManagerMembership.role, MemberRole.manager);
      expect(result.newManagerMembership.isActive, isTrue);
      expect(result.previousManagerMembership.role, MemberRole.member);
      expect(result.previousManagerMembership.isActive, isTrue);

      // Original Manager loses Manager write permissions but stays active member
      await expectLater(
        () => groupRepo.updateGroup(
          groupId: groupId,
          managerUid: manager.uid,
          name: 'Unauthorized Rename',
        ),
        throwsA(isA<RoleAuthorizationException>()),
      );

      // New Manager now has full control (and can transfer onward)
      final renamed = await groupRepo.updateGroup(
        groupId: groupId,
        managerUid: 'mem_registered',
        name: 'Room 702 Updated',
      );
      expect(renamed.name, 'Room 702 Updated');
      expect(renamed.managerUid, 'mem_registered');
      expect(renamed.createdBy, manager.uid);
    });
  });

  group('Single-Group Auto-Binding & Settings UI Integration', () {
    testWidgets('single group auto-binds silently on launch without extra group-picker screen, and Manager can create/edit group while preserving Hive', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final messVm = Get.put(MessViewModel(), permanent: true);
      messVm.wipeAllData();
      messVm.addMember('Local Hive Member');

      final backend = InMemoryGroupBackend();
      final groupRepo = GroupRepository(dataSource: backend);
      final roleRepo = RoleRepository(dataSource: backend);

      final managerProfile = _buildUser(
        uid: 'mgr_ui',
        name: 'Shahria',
        email: 'shahria@example.com',
        role: MemberRole.manager,
      );

      final authVm = Get.put(
        AuthViewModel(
          repository: GroupTestAuthRepository(
            sessionUser: const AuthSessionUser(
              uid: 'mgr_ui',
              email: 'shahria@example.com',
              displayName: 'Shahria',
            ),
            profile: managerProfile,
          ),
          roleRepository: roleRepo,
          groupRepository: groupRepo,
        ),
        permanent: true,
      );

      await tester.pumpWidget(_buildTestableMessApp());
      await tester.pumpAndSettle();

      // Launches directly into Dashboard (no intermediate group-selection screen)
      expect(find.text('Member Breakdown'), findsOneWidget);
      expect(find.text('Local Hive Member'), findsOneWidget);

      // Open Menu -> Settings -> Create Mess Group
      await tester.tap(find.text('Menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();

      expect(find.text('Create Mess Group'), findsOneWidget);
      await tester.tap(find.text('Create Mess Group'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, 'Group Name'),
        'Dhanmondi Mess',
      );
      await tester.tap(find.widgetWithText(ElevatedButton, 'Create'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      await EasyLoading.dismiss(animation: false);
      await tester.pumpAndSettle();

      // Group bound automatically; single-group mode hides multi-group dropdown
      expect(authVm.activeGroup.value?.name, 'Dhanmondi Mess');
      expect(find.text('Dhanmondi Mess'), findsOneWidget);
      expect(find.text('Active'), findsOneWidget);
      expect(find.text('Active Group'), findsNothing);
      expect(find.text('Edit Group Settings'), findsOneWidget);

      // Local Hive data remains completely intact
      expect(HiveService.instance.rawMembers.length, 1);
      expect(HiveService.instance.rawMembers.first.name, 'Local Hive Member');
    });
  });
}
