import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/group_model.dart';
import '../models/membership_model.dart';
import '../models/user_model.dart';
import '../remote/firebase/app_firebase_service.dart';
import '../remote/firebase/firebase_auth_error_mapper.dart';
import '../remote/firebase/firebase_constants.dart';
import 'role_repository.dart';

class GroupCreationResult {
  final GroupModel group;
  final MembershipModel founderMembership;
  final GroupSettingsModel settings;

  const GroupCreationResult({
    required this.group,
    required this.founderMembership,
    required this.settings,
  });
}

abstract class GroupDataSource {
  bool get isAvailable;

  String generateGroupId();

  Future<GroupModel?> fetchGroup(String groupId);

  Future<GroupSettingsModel?> fetchGroupSettings(String groupId);

  Future<MembershipModel?> fetchMembership(String groupId, String userId);

  Future<List<MembershipModel>> fetchActiveMembershipsForUser(String userId);

  Future<void> commitCreateGroup({
    required GroupModel group,
    required MembershipModel founderMembership,
    required GroupSettingsModel settings,
  });

  Future<void> saveGroup(GroupModel group);

  Future<void> saveGroupSettings(GroupSettingsModel settings);

  Future<void> commitAddMember({
    required MembershipModel membership,
    required bool incrementMemberCount,
  });

  Future<void> updateUserActiveGroup({
    required String uid,
    required String groupId,
  });
}

class FirestoreGroupDataSource implements GroupDataSource {
  FirestoreGroupDataSource({AppFirebaseService? firebaseService})
    : _firebaseService = firebaseService ?? AppFirebaseService.instance;

  final AppFirebaseService _firebaseService;

  @override
  bool get isAvailable => _firebaseService.isInitialized;

  @override
  String generateGroupId() => _firebaseService.groupsCollection.doc().id;

  @override
  Future<GroupModel?> fetchGroup(String groupId) async {
    final snapshot = await _firebaseService.typedGroupDoc(groupId).get();
    return snapshot.data();
  }

  @override
  Future<GroupSettingsModel?> fetchGroupSettings(String groupId) async {
    final snapshot = await _firebaseService
        .typedGroupGeneralSettingsDoc(groupId)
        .get();
    return snapshot.data();
  }

  @override
  Future<MembershipModel?> fetchMembership(
    String groupId,
    String userId,
  ) async {
    final snapshot = await _firebaseService
        .typedGroupMemberDoc(groupId, userId)
        .get();
    return snapshot.data();
  }

  @override
  Future<List<MembershipModel>> fetchActiveMembershipsForUser(
    String userId,
  ) async {
    final query = await _firebaseService.membershipsCollectionGroup
        .where(FirebaseConstants.fieldUserId, isEqualTo: userId)
        .get();
    return query.docs
        .map((doc) => doc.data())
        .where((membership) => membership.isActive)
        .toList();
  }

  @override
  Future<void> commitCreateGroup({
    required GroupModel group,
    required MembershipModel founderMembership,
    required GroupSettingsModel settings,
  }) async {
    final batch = _firebaseService.batch();
    batch.set(_firebaseService.typedGroupDoc(group.id), group);
    batch.set(
      _firebaseService.typedGroupMemberDoc(group.id, founderMembership.userId),
      founderMembership,
    );
    batch.set(
      _firebaseService.typedGroupGeneralSettingsDoc(group.id),
      settings,
    );
    batch.update(
      _firebaseService.userDoc(founderMembership.userId),
      <String, dynamic>{
        'activeGroupId': group.id,
        'groupIds': FieldValue.arrayUnion(<String>[group.id]),
        FirebaseConstants.fieldUpdatedAt: _firebaseService.serverTimestamp,
      },
    );
    await batch.commit();
  }

  @override
  Future<void> saveGroup(GroupModel group) async {
    await _firebaseService.groupDoc(group.id).update(<String, dynamic>{
      'name': group.name,
      'managerUid': group.managerUid,
      'status': group.status.value,
      'memberCount': group.memberCount,
      FirebaseConstants.fieldUpdatedAt: Timestamp.fromDate(group.updatedAt),
    });
  }

  @override
  Future<void> saveGroupSettings(GroupSettingsModel settings) async {
    await _firebaseService
        .typedGroupGeneralSettingsDoc(settings.groupId)
        .set(settings);
  }

  @override
  Future<void> commitAddMember({
    required MembershipModel membership,
    required bool incrementMemberCount,
  }) async {
    final batch = _firebaseService.batch();
    batch.set(
      _firebaseService.typedGroupMemberDoc(
        membership.groupId,
        membership.userId,
      ),
      membership,
    );
    if (incrementMemberCount) {
      batch.update(_firebaseService.groupDoc(membership.groupId), <
        String,
        dynamic
      >{
        'memberCount': FieldValue.increment(1),
        FirebaseConstants.fieldUpdatedAt: _firebaseService.serverTimestamp,
      });
    }
    await batch.commit();
  }

  @override
  Future<void> updateUserActiveGroup({
    required String uid,
    required String groupId,
  }) async {
    await _firebaseService.userDoc(uid).update(<String, dynamic>{
      'activeGroupId': groupId,
      'groupIds': FieldValue.arrayUnion(<String>[groupId]),
      FirebaseConstants.fieldUpdatedAt: _firebaseService.serverTimestamp,
    });
  }
}

class GroupRepository {
  GroupRepository({
    GroupDataSource? dataSource,
    AppFirebaseService? firebaseService,
  }) : _dataSource =
           dataSource ??
           FirestoreGroupDataSource(firebaseService: firebaseService);

  final GroupDataSource _dataSource;

  Future<GroupCreationResult> createGroup({
    required UserModel creator,
    required String name,
    String currencySymbol = '৳',
    List<String>? expenseCategories,
    bool allowFounderCreation = false,
  }) async {
    if (creator.uid.trim().isEmpty ||
        (!allowFounderCreation && !creator.role.isManager)) {
      throw const RoleAuthorizationException(
        code: 'permission-denied',
        message: 'Only authorized Managers can create a group.',
      );
    }

    final trimmedName = name.trim();
    if (trimmedName.length < 2) {
      throw const RoleAuthorizationException(
        code: 'invalid-group-name',
        message: 'Group name must be at least 2 characters.',
      );
    }

    final now = DateTime.now();
    final groupId = _dataSource.generateGroupId();

    final group = GroupModel(
      id: groupId,
      name: trimmedName,
      managerUid: creator.uid,
      createdBy: creator.uid,
      status: GroupStatus.active,
      memberCount: 1,
      createdAt: now,
      updatedAt: now,
    );

    final founderMembership = MembershipModel(
      id: creator.uid,
      groupId: groupId,
      userId: creator.uid,
      displayName: creator.displayName,
      email: creator.email,
      role: MemberRole.manager,
      status: MembershipStatus.active,
      sortOrder: 0,
      joinedAt: now,
      updatedAt: now,
    );

    final defaultSettings = GroupSettingsModel.defaults(
      groupId: groupId,
      managerUid: creator.uid,
      currencySymbol: currencySymbol,
      timestamp: now,
    );
    final settings =
        (expenseCategories != null && expenseCategories.isNotEmpty)
        ? defaultSettings.copyWith(expenseCategories: expenseCategories)
        : defaultSettings;

    try {
      await _dataSource.commitCreateGroup(
        group: group,
        founderMembership: founderMembership,
        settings: settings,
      );
      return GroupCreationResult(
        group: group,
        founderMembership: founderMembership,
        settings: settings,
      );
    } catch (error) {
      if (error is RoleAuthorizationException) rethrow;
      throw FirebaseAuthErrorMapper.map(error);
    }
  }

  Future<GroupModel?> getGroup({
    required String groupId,
    required String requesterUid,
  }) async {
    if (!_dataSource.isAvailable ||
        groupId.trim().isEmpty ||
        requesterUid.trim().isEmpty) {
      return null;
    }

    await _requireActiveMembership(
      groupId: groupId.trim(),
      userId: requesterUid.trim(),
    );

    try {
      return await _dataSource.fetchGroup(groupId.trim());
    } catch (error) {
      throw FirebaseAuthErrorMapper.map(error);
    }
  }

  Future<List<GroupModel>> getUserGroups({required UserModel user}) async {
    if (!_dataSource.isAvailable || user.uid.trim().isEmpty) {
      return <GroupModel>[];
    }

    final candidateIds = <String>{...user.groupIds};
    if (user.activeGroupId != null && user.activeGroupId!.trim().isNotEmpty) {
      candidateIds.add(user.activeGroupId!.trim());
    }

    try {
      final queriedMemberships = await _dataSource
          .fetchActiveMembershipsForUser(user.uid);
      for (final membership in queriedMemberships) {
        if (membership.isActive && membership.groupId.isNotEmpty) {
          candidateIds.add(membership.groupId);
        }
      }
    } catch (_) {}

    final groups = <GroupModel>[];
    for (final groupId in candidateIds) {
      try {
        final membership = await _dataSource.fetchMembership(groupId, user.uid);
        if (membership == null || !membership.isActive) {
          continue;
        }
        final group = await _dataSource.fetchGroup(groupId);
        if (group != null) {
          groups.add(group);
        }
      } catch (_) {}
    }

    groups.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return groups;
  }

  Future<GroupModel> updateGroup({
    required String groupId,
    required String managerUid,
    String? name,
    GroupStatus? status,
  }) async {
    await _requireGroupManager(groupId: groupId, userId: managerUid);

    final existing = await _dataSource.fetchGroup(groupId);
    if (existing == null) {
      throw const RoleAuthorizationException(
        code: 'not-found',
        message: 'Group not found.',
      );
    }

    final updatedName = name?.trim();
    if (updatedName != null && updatedName.length < 2) {
      throw const RoleAuthorizationException(
        code: 'invalid-group-name',
        message: 'Group name must be at least 2 characters.',
      );
    }

    final updated = existing.copyWith(
      name: updatedName ?? existing.name,
      status: status ?? existing.status,
      updatedAt: DateTime.now(),
    );

    await _dataSource.saveGroup(updated);
    return updated;
  }

  Future<GroupSettingsModel?> getGroupSettings({
    required String groupId,
    required String requesterUid,
  }) async {
    if (!_dataSource.isAvailable ||
        groupId.trim().isEmpty ||
        requesterUid.trim().isEmpty) {
      return null;
    }

    await _requireActiveMembership(
      groupId: groupId.trim(),
      userId: requesterUid.trim(),
    );

    try {
      return await _dataSource.fetchGroupSettings(groupId.trim());
    } catch (error) {
      throw FirebaseAuthErrorMapper.map(error);
    }
  }

  Future<GroupSettingsModel> updateGroupSettings({
    required String groupId,
    required String managerUid,
    String? currencySymbol,
    List<String>? expenseCategories,
    bool? allowFractionalMeals,
    bool? allowMemberJoinRequests,
    String? activeInviteCode,
    bool clearActiveInviteCode = false,
  }) async {
    await _requireGroupManager(groupId: groupId, userId: managerUid);

    final now = DateTime.now();
    final existing =
        await _dataSource.fetchGroupSettings(groupId) ??
        GroupSettingsModel.defaults(
          groupId: groupId,
          managerUid: managerUid,
          timestamp: now,
        );

    final trimmedCurrency = currencySymbol?.trim();
    final updated = existing.copyWith(
      currencySymbol:
          (trimmedCurrency != null && trimmedCurrency.isNotEmpty)
          ? trimmedCurrency
          : existing.currencySymbol,
      expenseCategories:
          (expenseCategories != null && expenseCategories.isNotEmpty)
          ? expenseCategories
          : existing.expenseCategories,
      allowFractionalMeals: allowFractionalMeals,
      allowMemberJoinRequests: allowMemberJoinRequests,
      activeInviteCode: activeInviteCode,
      clearActiveInviteCode: clearActiveInviteCode,
      updatedBy: managerUid,
      updatedAt: now,
    );

    await _dataSource.saveGroupSettings(updated);
    return updated;
  }

  Future<MembershipModel> addMemberToGroup({
    required String groupId,
    required String managerUid,
    required String targetUid,
    required String displayName,
    String? email,
    MemberRole role = MemberRole.member,
    int sortOrder = 0,
  }) async {
    await _requireGroupManager(groupId: groupId, userId: managerUid);

    final trimmedTargetUid = targetUid.trim();
    final trimmedName = displayName.trim();
    if (trimmedTargetUid.isEmpty || trimmedName.isEmpty) {
      throw const RoleAuthorizationException(
        code: 'invalid-member',
        message: 'Valid user UID and display name are required.',
      );
    }

    final existing = await _dataSource.fetchMembership(
      groupId,
      trimmedTargetUid,
    );
    final isNewActiveMember = existing == null || !existing.isActive;

    final now = DateTime.now();
    final membership = MembershipModel(
      id: trimmedTargetUid,
      groupId: groupId,
      userId: trimmedTargetUid,
      displayName: trimmedName,
      email: email?.trim().isEmpty == true ? null : email?.trim().toLowerCase(),
      role: role,
      status: MembershipStatus.active,
      sortOrder: sortOrder,
      invitedBy: managerUid,
      joinedAt: existing?.joinedAt ?? now,
      updatedAt: now,
    );

    await _dataSource.commitAddMember(
      membership: membership,
      incrementMemberCount: isNewActiveMember,
    );
    return membership;
  }

  Future<GroupModel> switchActiveGroup({
    required String uid,
    required String groupId,
  }) async {
    await _requireActiveMembership(groupId: groupId, userId: uid);

    final group = await _dataSource.fetchGroup(groupId);
    if (group == null) {
      throw const RoleAuthorizationException(
        code: 'not-found',
        message: 'Group not found.',
      );
    }

    await _dataSource.updateUserActiveGroup(uid: uid, groupId: groupId);
    return group;
  }

  Future<MembershipModel> _requireActiveMembership({
    required String groupId,
    required String userId,
  }) async {
    final membership = await _dataSource.fetchMembership(groupId, userId);
    if (membership == null || !membership.isActive) {
      throw const RoleAuthorizationException(
        code: 'permission-denied',
        message: 'You do not belong to this group.',
      );
    }
    return membership;
  }

  Future<MembershipModel> _requireGroupManager({
    required String groupId,
    required String userId,
  }) async {
    final membership = await _requireActiveMembership(
      groupId: groupId,
      userId: userId,
    );
    if (!membership.role.isManager) {
      throw const RoleAuthorizationException(
        code: 'permission-denied',
        message: 'Only an active group Manager can manage this group.',
      );
    }
    return membership;
  }
}
