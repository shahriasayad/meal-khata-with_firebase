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

class UserGroupsLoadResult {
  final List<GroupModel> groups;
  final Map<String, MembershipModel> membershipsByGroupId;

  const UserGroupsLoadResult({
    required this.groups,
    required this.membershipsByGroupId,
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
        .limit(25)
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
    MembershipModel? verifiedMembership,
  }) async {
    if (!_dataSource.isAvailable ||
        groupId.trim().isEmpty ||
        requesterUid.trim().isEmpty) {
      return null;
    }

    await _requireActiveMembership(
      groupId: groupId.trim(),
      userId: requesterUid.trim(),
      verifiedMembership: verifiedMembership,
    );

    try {
      return await _dataSource.fetchGroup(groupId.trim());
    } catch (error) {
      throw FirebaseAuthErrorMapper.map(error);
    }
  }

  /// Loads all active groups for [user] while reusing memberships returned by
  /// the collection-group query so each membership doc is never fetched twice.
  Future<UserGroupsLoadResult> getUserGroupsWithMemberships({
    required UserModel user,
  }) async {
    if (!_dataSource.isAvailable || user.uid.trim().isEmpty) {
      return const UserGroupsLoadResult(
        groups: <GroupModel>[],
        membershipsByGroupId: <String, MembershipModel>{},
      );
    }

    final candidateIds = <String>{...user.groupIds};
    if (user.activeGroupId != null && user.activeGroupId!.trim().isNotEmpty) {
      candidateIds.add(user.activeGroupId!.trim());
    }

    final activeMembershipsByGroup = <String, MembershipModel>{};
    try {
      final queriedMemberships = await _dataSource
          .fetchActiveMembershipsForUser(user.uid);
      for (final membership in queriedMemberships) {
        if (membership.isActive && membership.groupId.isNotEmpty) {
          candidateIds.add(membership.groupId);
          activeMembershipsByGroup[membership.groupId] = membership;
        }
      }
    } catch (_) {}

    // Only verify candidateIds that were NOT already returned by the query.
    final missingIds = candidateIds
        .where((id) => id.trim().isNotEmpty && !activeMembershipsByGroup.containsKey(id))
        .toList();
    if (missingIds.isNotEmpty) {
      await Future.wait(
        missingIds.map((groupId) async {
          try {
            final membership = await _dataSource.fetchMembership(
              groupId,
              user.uid,
            );
            if (membership != null && membership.isActive) {
              activeMembershipsByGroup[groupId] = membership;
            }
          } catch (_) {}
        }),
      );
    }

    final activeGroupIds = activeMembershipsByGroup.keys.toList();
    final fetchedGroups = await Future.wait<GroupModel?>(
      activeGroupIds.map((groupId) async {
        try {
          return await _dataSource.fetchGroup(groupId);
        } catch (_) {
          return null;
        }
      }),
    );

    final groups = fetchedGroups.whereType<GroupModel>().toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

    return UserGroupsLoadResult(
      groups: groups,
      membershipsByGroupId: activeMembershipsByGroup,
    );
  }

  Future<List<GroupModel>> getUserGroups({required UserModel user}) async {
    final result = await getUserGroupsWithMemberships(user: user);
    return result.groups;
  }

  Future<GroupModel> updateGroup({
    required String groupId,
    required String managerUid,
    String? name,
    GroupStatus? status,
    MembershipModel? verifiedMembership,
    GroupModel? existingGroup,
  }) async {
    await _requireGroupManager(
      groupId: groupId,
      userId: managerUid,
      verifiedMembership: verifiedMembership,
    );

    final existing =
        (existingGroup != null && existingGroup.id == groupId)
        ? existingGroup
        : await _dataSource.fetchGroup(groupId);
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

    final nextName = updatedName ?? existing.name;
    final nextStatus = status ?? existing.status;
    if (nextName == existing.name && nextStatus == existing.status) {
      return existing;
    }

    final updated = existing.copyWith(
      name: nextName,
      status: nextStatus,
      updatedAt: DateTime.now(),
    );

    await _dataSource.saveGroup(updated);
    return updated;
  }

  Future<GroupSettingsModel?> getGroupSettings({
    required String groupId,
    required String requesterUid,
    MembershipModel? verifiedMembership,
  }) async {
    if (!_dataSource.isAvailable ||
        groupId.trim().isEmpty ||
        requesterUid.trim().isEmpty) {
      return null;
    }

    await _requireActiveMembership(
      groupId: groupId.trim(),
      userId: requesterUid.trim(),
      verifiedMembership: verifiedMembership,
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
    MembershipModel? verifiedMembership,
    GroupSettingsModel? existingSettings,
  }) async {
    await _requireGroupManager(
      groupId: groupId,
      userId: managerUid,
      verifiedMembership: verifiedMembership,
    );

    final now = DateTime.now();
    final existing =
        (existingSettings != null && existingSettings.groupId == groupId)
        ? existingSettings
        : (await _dataSource.fetchGroupSettings(groupId) ??
              GroupSettingsModel.defaults(
                groupId: groupId,
                managerUid: managerUid,
                timestamp: now,
              ));

    final trimmedCurrency = currencySymbol?.trim();
    final nextCurrency =
        (trimmedCurrency != null && trimmedCurrency.isNotEmpty)
        ? trimmedCurrency
        : existing.currencySymbol;
    final nextCategories =
        (expenseCategories != null && expenseCategories.isNotEmpty)
        ? expenseCategories
        : existing.expenseCategories;
    final nextFractional =
        allowFractionalMeals ?? existing.allowFractionalMeals;
    final nextJoinRequests =
        allowMemberJoinRequests ?? existing.allowMemberJoinRequests;
    final nextInviteCode = clearActiveInviteCode
        ? null
        : (activeInviteCode ?? existing.activeInviteCode);

    final bool hasChanged =
        nextCurrency != existing.currencySymbol ||
        !_listEquals(nextCategories, existing.expenseCategories) ||
        nextFractional != existing.allowFractionalMeals ||
        nextJoinRequests != existing.allowMemberJoinRequests ||
        nextInviteCode != existing.activeInviteCode;

    if (!hasChanged && existingSettings != null) {
      return existing;
    }

    final updated = existing.copyWith(
      currencySymbol: nextCurrency,
      expenseCategories: nextCategories,
      allowFractionalMeals: nextFractional,
      allowMemberJoinRequests: nextJoinRequests,
      activeInviteCode: activeInviteCode,
      clearActiveInviteCode: clearActiveInviteCode,
      updatedBy: managerUid,
      updatedAt: now,
    );

    await _dataSource.saveGroupSettings(updated);
    return updated;
  }

  static bool _listEquals(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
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
    MembershipModel? verifiedMembership,
  }) async {
    if (verifiedMembership != null &&
        verifiedMembership.groupId == groupId &&
        verifiedMembership.userId == userId &&
        verifiedMembership.isActive) {
      return verifiedMembership;
    }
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
    MembershipModel? verifiedMembership,
  }) async {
    final membership = await _requireActiveMembership(
      groupId: groupId,
      userId: userId,
      verifiedMembership: verifiedMembership,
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
