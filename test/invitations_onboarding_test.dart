import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:meal_khata/app.dart';
import 'package:meal_khata/core/utils/invitation_code_security.dart';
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

class SerializedInvitationStore implements RoleDataSource, GroupDataSource {
  final Map<String, GroupModel> groupsById = <String, GroupModel>{};
  final Map<String, GroupSettingsModel> settingsByGroupId =
      <String, GroupSettingsModel>{};
  final Map<String, Map<String, MembershipModel>> membershipsByGroup =
      <String, Map<String, MembershipModel>>{};
  final Map<String, InvitationModel> invitationsById =
      <String, InvitationModel>{};

  Future<void> _txChain = Future<void>.value();
  int _groupCounter = 1;

  @override
  bool get isAvailable => true;

  @override
  String generateGroupId() => 'grp_${_groupCounter++}';

  @override
  Future<GroupModel?> fetchGroup(String groupId) async => groupsById[groupId];

  @override
  Future<GroupSettingsModel?> fetchGroupSettings(String groupId) async =>
      settingsByGroupId[groupId];

  @override
  Future<MembershipModel?> fetchMembership(
    String groupId,
    String userId,
  ) async => membershipsByGroup[groupId]?[userId];

  @override
  Future<List<MembershipModel>> fetchActiveMembershipsForUser(
    String userId,
  ) async {
    final result = <MembershipModel>[];
    for (final groupMap in membershipsByGroup.values) {
      final m = groupMap[userId];
      if (m != null && m.isActive) result.add(m);
    }
    return result;
  }

  @override
  Future<MembershipModel?> fetchFirstMembershipForUser(String userId) async {
    for (final groupMap in membershipsByGroup.values) {
      final m = groupMap[userId];
      if (m != null && m.isActive) return m;
    }
    for (final groupMap in membershipsByGroup.values) {
      final m = groupMap[userId];
      if (m != null) return m;
    }
    return null;
  }

  @override
  Future<List<MembershipModel>> fetchGroupMembers(String groupId) async =>
      membershipsByGroup[groupId]?.values.toList() ?? <MembershipModel>[];

  @override
  Future<void> saveMembership(
    MembershipModel membership, {
    int memberCountDelta = 0,
  }) async {
    membershipsByGroup.putIfAbsent(
      membership.groupId,
      () => <String, MembershipModel>{},
    )[membership.userId] = membership;
    if (memberCountDelta != 0 && groupsById.containsKey(membership.groupId)) {
      final g = groupsById[membership.groupId]!;
      groupsById[membership.groupId] = g.copyWith(
        memberCount: g.memberCount + memberCountDelta,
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
  }) {
    final completer = Completer<MembershipModel>();
    _txChain = _txChain.then((_) async {
      try {
        await Future<void>.microtask(() {});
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
        await saveMembership(membership);
        completer.complete(membership);
      } catch (error, stackTrace) {
        completer.completeError(error, stackTrace);
      }
    });
    return completer.future;
  }

  @override
  Future<void> commitCreateGroup({
    required GroupModel group,
    required MembershipModel founderMembership,
    required GroupSettingsModel settings,
  }) async {
    groupsById[group.id] = group;
    settingsByGroupId[group.id] = settings;
    await saveMembership(founderMembership);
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
    await saveMembership(
      membership,
      memberCountDelta: incrementMemberCount ? 1 : 0,
    );
  }

  @override
  Future<void> updateUserActiveGroup({
    required String uid,
    required String groupId,
  }) async {}
}

class OnboardingAuthRepository extends AuthRepository {
  final StreamController<AuthSessionUser?> _controller =
      StreamController<AuthSessionUser?>.broadcast();
  final Map<String, UserModel> profilesByUid = <String, UserModel>{};
  AuthSessionUser? _currentUser;
  int _uidCounter = 1;
  int rollbackCount = 0;

  void setSignedIn(UserModel profile) {
    profilesByUid[profile.uid] = profile;
    _currentUser = AuthSessionUser(
      uid: profile.uid,
      email: profile.email,
      displayName: profile.displayName,
    );
    _controller.add(_currentUser);
  }

  @override
  AuthSessionUser? get currentUser => _currentUser;

  @override
  Stream<AuthSessionUser?> authStateChanges() async* {
    yield _currentUser;
    yield* _controller.stream;
  }

  @override
  Future<UserModel?> getUserProfile(String uid) async => profilesByUid[uid];

  @override
  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final uid = 'new_user_${_uidCounter++}';
    final now = DateTime.now();
    final profile = UserModel(
      uid: uid,
      displayName: name.trim(),
      email: email.trim().toLowerCase(),
      role: MemberRole.member,
      createdAt: now,
      updatedAt: now,
    );
    profilesByUid[uid] = profile;
    _currentUser = AuthSessionUser(
      uid: uid,
      email: profile.email,
      displayName: profile.displayName,
    );
    _controller.add(_currentUser);
    return profile;
  }

  @override
  Future<void> rollbackNewlyCreatedUser() async {
    rollbackCount++;
    final current = _currentUser;
    if (current != null) {
      profilesByUid.remove(current.uid);
    }
    _currentUser = null;
    _controller.add(null);
  }

  @override
  Future<void> signOut() async {
    _currentUser = null;
    _controller.add(null);
  }

  void dispose() {
    _controller.close();
  }
}

UserModel _user({
  required String uid,
  required String name,
  required String email,
  MemberRole role = MemberRole.member,
}) {
  final now = DateTime.now();
  return UserModel(
    uid: uid,
    displayName: name,
    email: email,
    role: role,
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
      'meal_khata_invitations_test',
    );
    Hive.init(tempDir.path);
    await HiveService.instance.init();
  });

  tearDown(() async {
    await EasyLoading.dismiss(animation: false);
    Get.reset();
  });

  group('InvitationCodeSecurity & Cryptographic Hashing', () {
    test('generates 4-digit numeric codes with SHA-256 hash and masked hint', () {
      final codeA = InvitationCodeSecurity.generateCode();
      expect(codeA.length, 4);
      expect(RegExp(r'^\d{4}$').hasMatch(codeA), isTrue);
      expect(InvitationCodeSecurity.isValidFormat(codeA), isTrue);
      expect(InvitationCodeSecurity.isValidFormat(' $codeA '), isTrue);
      expect(InvitationCodeSecurity.isValidFormat('SHORT'), isFalse);
      expect(InvitationCodeSecurity.isValidFormat('ABCD'), isFalse);
      expect(InvitationCodeSecurity.isValidFormat('123'), isFalse);
      expect(InvitationCodeSecurity.isValidFormat('12345'), isFalse);

      final hash = InvitationCodeSecurity.hashCodeValue(codeA);
      expect(hash.length, 64);
      expect(hash, InvitationCodeSecurity.hashCodeValue(' $codeA '));

      final hint = InvitationCodeSecurity.buildCodeHint(codeA);
      expect(hint, '${codeA.substring(0, 2)}••');
      expect(hint, isNot(codeA));
    });
  });

  group('Invitation Lifecycle, Concurrency & Approval Security', () {
    test('stores SHA-256 hash instead of plaintext code, blocks reuse, revocation, expiry, and concurrent double redemption', () async {
      final store = SerializedInvitationStore();
      final groupRepo = GroupRepository(dataSource: store);
      final roleRepo = RoleRepository(dataSource: store);

      final manager = _user(
        uid: 'mgr_1',
        name: 'Mess Manager',
        email: 'mgr@example.com',
        role: MemberRole.manager,
      );
      final created = await groupRepo.createGroup(
        creator: manager,
        name: 'Mirpur Mess',
      );
      final groupId = created.group.id;

      // 1. Generate invitation: Firestore payload contains hash, never plaintext
      final generated = await roleRepo.generateInvitationCode(
        groupId: groupId,
        groupName: created.group.name,
        manager: manager,
        validity: const Duration(hours: 24),
        requiresApproval: true,
      );

      final payload = generated.invitation.toFirestore();
      expect(payload['id'], InvitationCodeSecurity.hashCodeValue(generated.plainTextCode));
      expect(payload['codeHash'], payload['id']);
      expect(payload.values.contains(generated.plainTextCode), isFalse);
      expect(payload['status'], 'active');
      expect(payload['redeemedByUid'], isNull);

      // 2. Concurrent redemption by two users -> only ONE succeeds
      final userA = _user(uid: 'user_a', name: 'Alice', email: 'alice@example.com');
      final userB = _user(uid: 'user_b', name: 'Bob', email: 'bob@example.com');

      final results = await Future.wait<Object>(<Future<Object>>[
        roleRepo
            .redeemInvitationCode(
              rawCode: generated.plainTextCode,
              redeemingUser: userA,
            )
            .then<Object>((value) => value, onError: (Object e) => e),
        roleRepo
            .redeemInvitationCode(
              rawCode: generated.plainTextCode,
              redeemingUser: userB,
            )
            .then<Object>((value) => value, onError: (Object e) => e),
      ]);

      final successes = results.whereType<MembershipModel>().toList();
      final failures = results.whereType<RoleAuthorizationException>().toList();
      expect(successes.length, 1);
      expect(failures.length, 1);
      expect(failures.first.code, 'invitation-already-used');
      expect(successes.first.role, MemberRole.member);
      expect(successes.first.status, MembershipStatus.pending);

      final storedInv = await store.fetchInvitation(generated.invitation.id);
      expect(storedInv?.status, InvitationStatus.redeemed);
      expect(storedInv?.redeemedByUid, successes.first.userId);

      // 3. Revoked invitation cannot be redeemed
      final revocable = await roleRepo.generateInvitationCode(
        groupId: groupId,
        groupName: created.group.name,
        manager: manager,
      );
      await roleRepo.revokeInvitation(
        invitationId: revocable.invitation.id,
        managerUid: manager.uid,
      );
      await expectLater(
        () => roleRepo.redeemInvitationCode(
          rawCode: revocable.plainTextCode,
          redeemingUser: userB,
        ),
        throwsA(
          isA<RoleAuthorizationException>().having(
            (e) => e.code,
            'code',
            'invitation-revoked',
          ),
        ),
      );

      // 4. Expired invitation cannot be redeemed
      final expiring = await roleRepo.generateInvitationCode(
        groupId: groupId,
        groupName: created.group.name,
        manager: manager,
        validity: const Duration(hours: 1),
      );
      await expectLater(
        () => roleRepo.redeemInvitationCode(
          rawCode: expiring.plainTextCode,
          redeemingUser: userB,
          referenceTime: DateTime.now().add(const Duration(hours: 2)),
        ),
        throwsA(
          isA<RoleAuthorizationException>().having(
            (e) => e.code,
            'code',
            'invitation-expired',
          ),
        ),
      );
    });

    test('invalid invitation during registration rolls back newly created account', () async {
      final store = SerializedInvitationStore();
      final authRepo = OnboardingAuthRepository();
      addTearDown(authRepo.dispose);

      final authVm = AuthViewModel(
        repository: authRepo,
        roleRepository: RoleRepository(dataSource: store),
        groupRepository: GroupRepository(dataSource: store),
      );
      addTearDown(authVm.onClose);

      final unknownCode = InvitationCodeSecurity.generateCode();
      await expectLater(
        () => authVm.registerWithInvitation(
          name: 'Uninvited User',
          email: 'uninvited@example.com',
          password: 'password123',
          invitationCode: unknownCode,
        ),
        throwsA(isA<RoleAuthorizationException>()),
      );

      expect(authRepo.rollbackCount, 1);
      expect(authRepo.profilesByUid, isEmpty);
      expect(authVm.isAuthenticated, isFalse);
    });
  });

  group('Member Approval Gate & Manager Invitations UI', () {
    testWidgets('pending member is blocked from Dashboard until Manager approves request', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final store = SerializedInvitationStore();
      final groupRepo = GroupRepository(dataSource: store);
      final roleRepo = RoleRepository(dataSource: store);
      final authRepo = OnboardingAuthRepository();
      addTearDown(authRepo.dispose);

      final manager = _user(
        uid: 'mgr_ui',
        name: 'Shahria Manager',
        email: 'mgr@example.com',
        role: MemberRole.manager,
      );
      final created = await groupRepo.createGroup(
        creator: manager,
        name: 'Banani Mess',
      );
      final generated = await roleRepo.generateInvitationCode(
        groupId: created.group.id,
        groupName: created.group.name,
        manager: manager,
        requiresApproval: true,
      );

      final authVm = Get.put(
        AuthViewModel(
          repository: authRepo,
          roleRepository: roleRepo,
          groupRepository: groupRepo,
        ),
        permanent: true,
      );

      // Member registers with valid approval-required invite
      final pendingMembership = await authVm.registerWithInvitation(
        name: 'Hasan Member',
        email: 'hasan@example.com',
        password: 'password123',
        invitationCode: generated.plainTextCode,
      );
      expect(pendingMembership.isPending, isTrue);

      await tester.pumpWidget(_buildTestableMessApp());
      await tester.pumpAndSettle();

      // Pending Member is held on Awaiting Manager Approval and CANNOT see Dashboard
      expect(find.text('Awaiting Manager Approval'), findsOneWidget);
      expect(find.text('Dashboard'), findsNothing);

      // Manager approves the pending request
      await roleRepo.approveMembershipRequest(
        groupId: created.group.id,
        managerUid: manager.uid,
        targetUserId: pendingMembership.userId,
      );

      // Member taps Check Approval Status -> enters Dashboard
      await tester.tap(find.text('Check Approval Status'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      await EasyLoading.dismiss(animation: false);
      await tester.pumpAndSettle();

      expect(find.text('Dashboard'), findsWidgets);
      expect(find.text('Awaiting Manager Approval'), findsNothing);
    });

    testWidgets('Manager can open Invitations & Approvals from Settings, generate code, and revoke it', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      Get.put(MessViewModel(), permanent: true);

      final store = SerializedInvitationStore();
      final groupRepo = GroupRepository(dataSource: store);
      final roleRepo = RoleRepository(dataSource: store);
      final authRepo = OnboardingAuthRepository();
      addTearDown(authRepo.dispose);

      final manager = _user(
        uid: 'mgr_inv_ui',
        name: 'Manager UI',
        email: 'mgrui@example.com',
        role: MemberRole.manager,
      );
      final created = await groupRepo.createGroup(
        creator: manager,
        name: 'Gulshan Mess',
      );
      final managerWithGroup = manager.copyWith(
        activeGroupId: created.group.id,
        groupIds: <String>[created.group.id],
      );
      authRepo.setSignedIn(managerWithGroup);

      Get.put(
        AuthViewModel(
          repository: authRepo,
          roleRepository: roleRepo,
          groupRepository: groupRepo,
        ),
        permanent: true,
      );

      await tester.pumpWidget(_buildTestableMessApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();

      expect(find.text('Invitations & Approvals'), findsOneWidget);
      await tester.tap(find.text('Invitations & Approvals'));
      await tester.pumpAndSettle();

      expect(find.text('New Invite'), findsOneWidget);
      await tester.tap(find.text('New Invite'));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ElevatedButton, 'Generate'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      await EasyLoading.dismiss(animation: false);
      await tester.pumpAndSettle();

      expect(find.text('Invitation Code Ready'), findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      // Active invitation appears with Revoke button
      expect(find.text('Active'), findsOneWidget);
      expect(find.text('Revoke'), findsOneWidget);

      await tester.tap(find.text('Revoke'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      await EasyLoading.dismiss(animation: false);
      await tester.pumpAndSettle();

      expect(find.text('Revoked'), findsOneWidget);
    });

    testWidgets('Manager creates account via Manager tab with Mess Group Name and enters Dashboard immediately', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final store = SerializedInvitationStore();
      final groupRepo = GroupRepository(dataSource: store);
      final roleRepo = RoleRepository(dataSource: store);
      final authRepo = OnboardingAuthRepository();
      addTearDown(authRepo.dispose);

      final authVm = Get.put(
        AuthViewModel(
          repository: authRepo,
          roleRepository: roleRepo,
          groupRepository: groupRepo,
        ),
        permanent: true,
      );

      await tester.pumpWidget(_buildTestableMessApp());
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(TextButton, 'Create Account'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Manager'));
      await tester.pumpAndSettle();

      expect(find.text('Create Mess Group'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Full Name'),
        'Rafi Manager',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email'),
        'rafi@example.com',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'),
        'secure123',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Confirm Password'),
        'secure123',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Mess Group Name'),
        'North Mess',
      );

      final createButton = find.widgetWithText(
        ElevatedButton,
        'Create Manager Account',
      );
      await tester.ensureVisible(createButton);
      await tester.pumpAndSettle();
      await tester.tap(createButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      await EasyLoading.dismiss(animation: false);
      await tester.pumpAndSettle();

      expect(authVm.isAuthenticated, isTrue);
      expect(authVm.isManager, isTrue);
      expect(authVm.activeGroup.value?.name, 'North Mess');
      expect(find.text('Dashboard'), findsWidgets);
    });
  });
}
