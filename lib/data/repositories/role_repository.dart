import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/permissions/role_permissions.dart';
import '../models/invitation_model.dart';
import '../models/membership_model.dart';
import '../models/user_model.dart';
import '../remote/firebase/app_firebase_service.dart';
import '../remote/firebase/firebase_auth_error_mapper.dart';
import '../remote/firebase/firebase_constants.dart';

class RoleAuthorizationException implements Exception {
  final String code;
  final String message;

  const RoleAuthorizationException({
    required this.code,
    required this.message,
  });

  @override
  String toString() => message;
}

abstract class RoleDataSource {
  bool get isAvailable;

  String generateInvitationId();

  Future<MembershipModel?> fetchMembership(String groupId, String userId);

  Future<MembershipModel?> fetchFirstActiveMembershipForUser(String userId);

  Future<List<MembershipModel>> fetchGroupMembers(String groupId);

  Future<void> saveMembership(
    MembershipModel membership, {
    int memberCountDelta = 0,
  });

  Future<InvitationModel?> fetchInvitation(String invitationId);

  Future<void> saveInvitation(InvitationModel invitation);

  Future<void> commitAcceptedInvitation({
    required InvitationModel acceptedInvitation,
    required MembershipModel membership,
  });
}

class FirestoreRoleDataSource implements RoleDataSource {
  FirestoreRoleDataSource({AppFirebaseService? firebaseService})
    : _firebaseService = firebaseService ?? AppFirebaseService.instance;

  final AppFirebaseService _firebaseService;

  @override
  bool get isAvailable => _firebaseService.isInitialized;

  @override
  String generateInvitationId() =>
      _firebaseService.typedInvitationsCollection.doc().id;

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
  Future<MembershipModel?> fetchFirstActiveMembershipForUser(
    String userId,
  ) async {
    final query = await _firebaseService.membershipsCollectionGroup
        .where(FirebaseConstants.fieldUserId, isEqualTo: userId)
        .where(
          FirebaseConstants.fieldStatus,
          isEqualTo: MembershipStatus.active.value,
        )
        .limit(1)
        .get();
    if (query.docs.isEmpty) {
      return null;
    }
    return query.docs.first.data();
  }

  @override
  Future<List<MembershipModel>> fetchGroupMembers(String groupId) async {
    final snapshot = await _firebaseService
        .typedGroupMembersCollection(groupId)
        .get();
    return snapshot.docs.map((doc) => doc.data()).toList();
  }

  @override
  Future<void> saveMembership(
    MembershipModel membership, {
    int memberCountDelta = 0,
  }) async {
    if (memberCountDelta == 0) {
      await _firebaseService
          .typedGroupMemberDoc(membership.groupId, membership.userId)
          .set(membership);
      return;
    }

    final batch = _firebaseService.batch();
    batch.set(
      _firebaseService.typedGroupMemberDoc(
        membership.groupId,
        membership.userId,
      ),
      membership,
    );
    batch.update(_firebaseService.groupDoc(membership.groupId), <
      String,
      dynamic
    >{
      'memberCount': FieldValue.increment(memberCountDelta),
      FirebaseConstants.fieldUpdatedAt: _firebaseService.serverTimestamp,
    });
    await batch.commit();
  }

  @override
  Future<InvitationModel?> fetchInvitation(String invitationId) async {
    final snapshot = await _firebaseService
        .typedInvitationDoc(invitationId)
        .get();
    return snapshot.data();
  }

  @override
  Future<void> saveInvitation(InvitationModel invitation) async {
    await _firebaseService.typedInvitationDoc(invitation.id).set(invitation);
  }

  @override
  Future<void> commitAcceptedInvitation({
    required InvitationModel acceptedInvitation,
    required MembershipModel membership,
  }) async {
    final batch = _firebaseService.batch();
    batch.set(
      _firebaseService.typedInvitationDoc(acceptedInvitation.id),
      acceptedInvitation,
    );
    batch.set(
      _firebaseService.typedGroupMemberDoc(
        membership.groupId,
        membership.userId,
      ),
      membership,
    );
    batch.update(_firebaseService.userDoc(membership.userId), <String, dynamic>{
      'activeGroupId': membership.groupId,
      'groupIds': FieldValue.arrayUnion(<String>[membership.groupId]),
      FirebaseConstants.fieldUpdatedAt: _firebaseService.serverTimestamp,
    });
    await batch.commit();
  }
}

class RoleRepository {
  RoleRepository({
    RoleDataSource? dataSource,
    AppFirebaseService? firebaseService,
  }) : _dataSource =
           dataSource ??
           FirestoreRoleDataSource(firebaseService: firebaseService);

  final RoleDataSource _dataSource;

  Future<MembershipModel?> getGroupMembership({
    required String groupId,
    required String userId,
  }) async {
    if (!_dataSource.isAvailable ||
        groupId.trim().isEmpty ||
        userId.trim().isEmpty) {
      return null;
    }

    try {
      return await _dataSource.fetchMembership(groupId.trim(), userId.trim());
    } catch (error) {
      throw FirebaseAuthErrorMapper.map(error);
    }
  }

  Future<MembershipModel?> resolveActiveMembershipForUser(
    UserModel user,
  ) async {
    if (!_dataSource.isAvailable || user.uid.trim().isEmpty) {
      return null;
    }

    final preferredGroupId = user.activeGroupId?.trim();
    if (preferredGroupId != null && preferredGroupId.isNotEmpty) {
      return getGroupMembership(
        groupId: preferredGroupId,
        userId: user.uid,
      );
    }

    if (user.groupIds.isNotEmpty) {
      return getGroupMembership(
        groupId: user.groupIds.first,
        userId: user.uid,
      );
    }

    try {
      return await _dataSource.fetchFirstActiveMembershipForUser(user.uid);
    } catch (_) {
      return null;
    }
  }

  Future<List<MembershipModel>> getGroupMembers({
    required String groupId,
    required String requesterUid,
  }) async {
    final callerMembership = await _requireActiveGroupMember(
      groupId: groupId,
      userId: requesterUid,
    );

    if (!RolePermissionService.canAccessGroup(
      isAuthenticated: true,
      targetGroupId: groupId,
      membership: callerMembership,
    )) {
      throw const RoleAuthorizationException(
        code: 'permission-denied',
        message: 'You are not authorized to view members of this group.',
      );
    }

    final members = await _dataSource.fetchGroupMembers(groupId);
    members.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return members;
  }

  Future<MembershipModel> requestGroupMembership({
    required String groupId,
    required UserModel requester,
  }) async {
    final trimmedGroupId = groupId.trim();
    if (trimmedGroupId.isEmpty || requester.uid.trim().isEmpty) {
      throw const RoleAuthorizationException(
        code: 'invalid-argument',
        message: 'Valid group and user are required.',
      );
    }

    final existing = await getGroupMembership(
      groupId: trimmedGroupId,
      userId: requester.uid,
    );
    if (existing != null && existing.isActive) {
      throw const RoleAuthorizationException(
        code: 'already-member',
        message: 'You are already an active member of this group.',
      );
    }

    final now = DateTime.now();
    final pendingMembership = MembershipModel(
      id: requester.uid,
      groupId: trimmedGroupId,
      userId: requester.uid,
      displayName: requester.displayName,
      email: requester.email,
      role: MemberRole.member,
      status: MembershipStatus.pending,
      joinedAt: now,
      updatedAt: now,
    );

    await _dataSource.saveMembership(pendingMembership);
    return pendingMembership;
  }

  Future<MembershipModel> approveMembershipRequest({
    required String groupId,
    required String managerUid,
    required String targetUserId,
  }) async {
    await _requireGroupManager(groupId: groupId, userId: managerUid);

    final target = await getGroupMembership(
      groupId: groupId,
      userId: targetUserId,
    );
    if (target == null || !target.isPending) {
      throw const RoleAuthorizationException(
        code: 'not-found',
        message: 'Pending membership request not found.',
      );
    }

    final approved = target.copyWith(
      status: MembershipStatus.active,
      invitedBy: managerUid,
      updatedAt: DateTime.now(),
    );

    await _dataSource.saveMembership(approved, memberCountDelta: 1);
    return approved;
  }

  Future<void> rejectMembershipRequest({
    required String groupId,
    required String managerUid,
    required String targetUserId,
  }) async {
    await _requireGroupManager(groupId: groupId, userId: managerUid);

    final target = await getGroupMembership(
      groupId: groupId,
      userId: targetUserId,
    );
    if (target == null || !target.isPending) {
      throw const RoleAuthorizationException(
        code: 'invalid-state',
        message: 'Only pending membership requests can be rejected.',
      );
    }

    final rejected = target.copyWith(
      status: MembershipStatus.removed,
      updatedAt: DateTime.now(),
    );
    await _dataSource.saveMembership(rejected);
  }

  Future<MembershipModel> updateMemberRole({
    required String groupId,
    required String managerUid,
    required String targetUserId,
    required MemberRole newRole,
  }) async {
    await _requireGroupManager(groupId: groupId, userId: managerUid);

    final target = await getGroupMembership(
      groupId: groupId,
      userId: targetUserId,
    );
    if (target == null || !target.isActive) {
      throw const RoleAuthorizationException(
        code: 'not-found',
        message: 'Active group member not found.',
      );
    }

    if (target.role.isManager && !newRole.isManager) {
      final allMembers = await getGroupMembers(
        groupId: groupId,
        requesterUid: managerUid,
      );
      final activeManagerCount = allMembers
          .where((member) => member.isActive && member.role.isManager)
          .length;
      if (activeManagerCount <= 1) {
        throw const RoleAuthorizationException(
          code: 'last-manager',
          message: 'A group must retain at least one active Manager.',
        );
      }
    }

    final updated = target.copyWith(
      role: newRole,
      updatedAt: DateTime.now(),
    );
    await _dataSource.saveMembership(updated);
    return updated;
  }

  Future<void> removeGroupMember({
    required String groupId,
    required String managerUid,
    required String targetUserId,
  }) async {
    await _requireGroupManager(groupId: groupId, userId: managerUid);

    if (managerUid == targetUserId) {
      throw const RoleAuthorizationException(
        code: 'cannot-remove-self',
        message: 'Managers cannot remove themselves directly.',
      );
    }

    final target = await getGroupMembership(
      groupId: groupId,
      userId: targetUserId,
    );
    if (target == null || !target.isActive) {
      throw const RoleAuthorizationException(
        code: 'not-found',
        message: 'Active group member not found.',
      );
    }

    final removed = target.copyWith(
      status: MembershipStatus.removed,
      updatedAt: DateTime.now(),
    );

    await _dataSource.saveMembership(removed, memberCountDelta: -1);
  }

  Future<InvitationModel> createInvitation({
    required String groupId,
    required String groupName,
    required UserModel manager,
    required String inviteeEmail,
    String? inviteeUserId,
    MemberRole role = MemberRole.member,
    Duration validity = const Duration(days: 7),
  }) async {
    await _requireGroupManager(groupId: groupId, userId: manager.uid);

    final normalizedEmail = inviteeEmail.trim().toLowerCase();
    if (normalizedEmail.isEmpty) {
      throw const RoleAuthorizationException(
        code: 'invalid-email',
        message: 'Invitee email is required.',
      );
    }

    final now = DateTime.now();
    final invitation = InvitationModel(
      id: _dataSource.generateInvitationId(),
      groupId: groupId,
      groupName: groupName.trim(),
      invitedBy: manager.uid,
      invitedByName: manager.displayName,
      inviteeEmail: normalizedEmail,
      inviteeUserId: inviteeUserId,
      role: role,
      status: InvitationStatus.pending,
      expiresAt: now.add(validity),
      createdAt: now,
    );

    await _dataSource.saveInvitation(invitation);
    return invitation;
  }

  Future<void> revokeInvitation({
    required String invitationId,
    required String managerUid,
  }) async {
    final invitation = await _dataSource.fetchInvitation(invitationId);
    if (invitation == null) {
      throw const RoleAuthorizationException(
        code: 'not-found',
        message: 'Invitation not found.',
      );
    }

    await _requireGroupManager(
      groupId: invitation.groupId,
      userId: managerUid,
    );

    final revoked = invitation.copyWith(
      status: InvitationStatus.revoked,
      respondedAt: DateTime.now(),
    );
    await _dataSource.saveInvitation(revoked);
  }

  Future<MembershipModel> acceptInvitation({
    required String invitationId,
    required UserModel acceptingUser,
  }) async {
    final invitation = await _dataSource.fetchInvitation(invitationId);
    if (invitation == null || !invitation.status.isPending) {
      throw const RoleAuthorizationException(
        code: 'invalid-invitation',
        message: 'This invitation is no longer valid.',
      );
    }

    if (invitation.isExpired) {
      throw const RoleAuthorizationException(
        code: 'invitation-expired',
        message: 'This invitation has expired.',
      );
    }

    final emailMatches =
        invitation.inviteeEmail != null &&
        invitation.inviteeEmail == acceptingUser.email.trim().toLowerCase();
    final uidMatches =
        invitation.inviteeUserId != null &&
        invitation.inviteeUserId == acceptingUser.uid;

    if (!emailMatches && !uidMatches) {
      throw const RoleAuthorizationException(
        code: 'permission-denied',
        message: 'This invitation belongs to a different account.',
      );
    }

    final now = DateTime.now();
    final acceptedInvitation = invitation.copyWith(
      status: InvitationStatus.accepted,
      inviteeUserId: acceptingUser.uid,
      respondedAt: now,
    );
    final membership = MembershipModel(
      id: acceptingUser.uid,
      groupId: invitation.groupId,
      userId: acceptingUser.uid,
      displayName: acceptingUser.displayName,
      email: acceptingUser.email,
      role: invitation.role,
      status: MembershipStatus.active,
      invitedBy: invitation.invitedBy,
      invitationId: invitation.id,
      joinedAt: now,
      updatedAt: now,
    );

    await _dataSource.commitAcceptedInvitation(
      acceptedInvitation: acceptedInvitation,
      membership: membership,
    );
    return membership;
  }

  Future<MembershipModel> _requireActiveGroupMember({
    required String groupId,
    required String userId,
  }) async {
    final membership = await getGroupMembership(
      groupId: groupId,
      userId: userId,
    );
    if (membership == null || !membership.isActive) {
      throw const RoleAuthorizationException(
        code: 'permission-denied',
        message: 'You do not have active access to this group.',
      );
    }
    return membership;
  }

  Future<MembershipModel> _requireGroupManager({
    required String groupId,
    required String userId,
  }) async {
    final membership = await _requireActiveGroupMember(
      groupId: groupId,
      userId: userId,
    );
    if (!membership.role.isManager) {
      throw const RoleAuthorizationException(
        code: 'permission-denied',
        message: 'Only an active group Manager can perform this operation.',
      );
    }
    return membership;
  }
}
