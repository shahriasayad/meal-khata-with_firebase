import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/permissions/role_permissions.dart';
import '../../core/utils/invitation_code_security.dart';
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

  Future<MembershipModel?> fetchMembership(String groupId, String userId);

  Future<MembershipModel?> fetchFirstMembershipForUser(String userId);

  Future<List<MembershipModel>> fetchGroupMembers(String groupId);

  Future<void> saveMembership(
    MembershipModel membership, {
    int memberCountDelta = 0,
  });

  Future<InvitationModel?> fetchInvitation(String invitationId);

  Future<List<InvitationModel>> fetchGroupInvitations(String groupId);

  Future<void> saveInvitation(InvitationModel invitation);

  Future<MembershipModel> redeemInvitationAtomically({
    required String codeHash,
    required UserModel redeemingUser,
    required DateTime now,
  });
}

class FirestoreRoleDataSource implements RoleDataSource {
  FirestoreRoleDataSource({AppFirebaseService? firebaseService})
    : _firebaseService = firebaseService ?? AppFirebaseService.instance;

  final AppFirebaseService _firebaseService;

  @override
  bool get isAvailable => _firebaseService.isInitialized;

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
  Future<MembershipModel?> fetchFirstMembershipForUser(
    String userId,
  ) async {
    final query = await _firebaseService.membershipsCollectionGroup
        .where(FirebaseConstants.fieldUserId, isEqualTo: userId)
        .limit(5)
        .get();
    if (query.docs.isEmpty) {
      return null;
    }
    final memberships = query.docs.map((doc) => doc.data()).toList();
    for (final membership in memberships) {
      if (membership.isActive) return membership;
    }
    for (final membership in memberships) {
      if (membership.isPending) return membership;
    }
    return memberships.first;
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
  Future<List<InvitationModel>> fetchGroupInvitations(String groupId) async {
    final query = await _firebaseService.typedInvitationsCollection
        .where(FirebaseConstants.fieldGroupId, isEqualTo: groupId)
        .get();
    return query.docs.map((doc) => doc.data()).toList();
  }

  @override
  Future<void> saveInvitation(InvitationModel invitation) async {
    if (invitation.status.isRevoked) {
      await _firebaseService.invitationDoc(invitation.id).update(<String, dynamic>{
        FirebaseConstants.fieldStatus: invitation.status.value,
      });
      return;
    }
    await _firebaseService.typedInvitationDoc(invitation.id).set(invitation);
  }

  @override
  Future<MembershipModel> redeemInvitationAtomically({
    required String codeHash,
    required UserModel redeemingUser,
    required DateTime now,
  }) async {
    final invRef = _firebaseService.typedInvitationDoc(codeHash);
    final rawInvRef = _firebaseService.invitationDoc(codeHash);

    return _firebaseService.runTransaction<MembershipModel>((
      transaction,
    ) async {
      final invSnapshot = await transaction.get(invRef);
      final invitation = invSnapshot.data();

      RoleRepository.validateInvitationForRedemption(
        invitation: invitation,
        redeemingUser: redeemingUser,
        now: now,
      );

      final validInvitation = invitation!;
      final memberRef = _firebaseService.typedGroupMemberDoc(
        validInvitation.groupId,
        redeemingUser.uid,
      );
      final existingMemberSnap = await transaction.get(memberRef);
      final existingMember = existingMemberSnap.data();
      if (existingMember != null &&
          (existingMember.isActive || existingMember.isPending)) {
        throw const RoleAuthorizationException(
          code: 'already-member',
          message: 'You already have a membership record in this group.',
        );
      }

      final initialStatus = validInvitation.requiresApproval
          ? MembershipStatus.pending
          : MembershipStatus.active;

      final membership = MembershipModel(
        id: redeemingUser.uid,
        groupId: validInvitation.groupId,
        userId: redeemingUser.uid,
        displayName: redeemingUser.displayName,
        email: redeemingUser.email,
        role: MemberRole.member,
        status: initialStatus,
        invitedBy: validInvitation.createdBy,
        invitationId: validInvitation.id,
        joinedAt: now,
        updatedAt: now,
      );

      transaction.update(rawInvRef, <String, dynamic>{
        FirebaseConstants.fieldStatus: InvitationStatus.redeemed.value,
        'redeemedByUid': redeemingUser.uid,
        'redeemedByName': redeemingUser.displayName,
        'redeemedAt': Timestamp.fromDate(now),
      });
      transaction.set(memberRef, membership);
      transaction.update(
        _firebaseService.userDoc(redeemingUser.uid),
        <String, dynamic>{
          'activeGroupId': validInvitation.groupId,
          'groupIds': FieldValue.arrayUnion(<String>[validInvitation.groupId]),
          FirebaseConstants.fieldUpdatedAt: _firebaseService.serverTimestamp,
        },
      );

      return membership;
    });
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

  static void validateInvitationForRedemption({
    required InvitationModel? invitation,
    required UserModel redeemingUser,
    required DateTime now,
  }) {
    if (invitation == null) {
      throw const RoleAuthorizationException(
        code: 'invalid-invitation',
        message: 'Invalid invitation code.',
      );
    }

    if (invitation.status.isRevoked) {
      throw const RoleAuthorizationException(
        code: 'invitation-revoked',
        message: 'This invitation has been revoked.',
      );
    }

    if (invitation.status.isRedeemed || invitation.redeemedByUid != null) {
      throw const RoleAuthorizationException(
        code: 'invitation-already-used',
        message: 'This invitation code has already been redeemed.',
      );
    }

    if (invitation.status.isExpiredStatus || invitation.isExpiredAt(now)) {
      throw const RoleAuthorizationException(
        code: 'invitation-expired',
        message: 'This invitation code has expired.',
      );
    }

    if (!invitation.status.isActive) {
      throw const RoleAuthorizationException(
        code: 'invalid-invitation',
        message: 'This invitation is not active.',
      );
    }

    final targetEmail = invitation.inviteeEmail?.trim().toLowerCase();
    if (targetEmail != null &&
        targetEmail.isNotEmpty &&
        targetEmail != redeemingUser.email.trim().toLowerCase()) {
      throw const RoleAuthorizationException(
        code: 'permission-denied',
        message: 'This invitation code was issued for a different email.',
      );
    }
  }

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
      final preferred = await getGroupMembership(
        groupId: preferredGroupId,
        userId: user.uid,
      );
      if (preferred != null) return preferred;
    }

    if (user.groupIds.isNotEmpty) {
      for (final groupId in user.groupIds) {
        final candidate = await getGroupMembership(
          groupId: groupId,
          userId: user.uid,
        );
        if (candidate != null) return candidate;
      }
    }

    try {
      return await _dataSource.fetchFirstMembershipForUser(user.uid);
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

  Future<List<MembershipModel>> getPendingMembershipRequests({
    required String groupId,
    required String managerUid,
  }) async {
    await _requireGroupManager(groupId: groupId, userId: managerUid);

    final members = await _dataSource.fetchGroupMembers(groupId);
    final pending = members.where((member) => member.isPending).toList()
      ..sort((a, b) => a.joinedAt.compareTo(b.joinedAt));
    return pending;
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

  Future<GeneratedInvitationResult> generateInvitationCode({
    required String groupId,
    required String groupName,
    required UserModel manager,
    Duration validity = const Duration(days: 7),
    bool requiresApproval = true,
    String? inviteeEmail,
  }) async {
    await _requireGroupManager(groupId: groupId, userId: manager.uid);

    if (validity.inMinutes <= 0) {
      throw const RoleAuthorizationException(
        code: 'invalid-expiration',
        message: 'Invitation expiration must be in the future.',
      );
    }

    final normalizedOptionalEmail = inviteeEmail?.trim().toLowerCase();
    String? plainTextCode;
    String? codeHash;
    for (int attempt = 0; attempt < 15; attempt++) {
      final candidate = InvitationCodeSecurity.generateCode();
      final candidateHash = InvitationCodeSecurity.hashCodeValue(candidate);
      final existing = await _dataSource.fetchInvitation(candidateHash);
      if (existing == null) {
        plainTextCode = candidate;
        codeHash = candidateHash;
        break;
      }
    }
    if (plainTextCode == null || codeHash == null) {
      throw const RoleAuthorizationException(
        code: 'code-generation-failed',
        message: 'Unable to generate a unique 4-digit code. Please try again.',
      );
    }

    final codeHint = InvitationCodeSecurity.buildCodeHint(plainTextCode);
    final now = DateTime.now();

    final invitation = InvitationModel(
      id: codeHash,
      codeHash: codeHash,
      codeHint: codeHint,
      groupId: groupId,
      groupName: groupName.trim(),
      createdBy: manager.uid,
      createdByName: manager.displayName,
      inviteeEmail:
          (normalizedOptionalEmail == null || normalizedOptionalEmail.isEmpty)
          ? null
          : normalizedOptionalEmail,
      requiresApproval: requiresApproval,
      createdAt: now,
      expiresAt: now.add(validity),
      status: InvitationStatus.active,
    );

    await _dataSource.saveInvitation(invitation);
    return GeneratedInvitationResult(
      invitation: invitation,
      plainTextCode: plainTextCode,
    );
  }

  Future<List<InvitationModel>> getGroupInvitations({
    required String groupId,
    required String managerUid,
  }) async {
    await _requireGroupManager(groupId: groupId, userId: managerUid);

    final invitations = await _dataSource.fetchGroupInvitations(groupId);
    invitations.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return invitations;
  }

  Future<InvitationModel> revokeInvitation({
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

    if (invitation.status.isRedeemed || invitation.redeemedByUid != null) {
      throw const RoleAuthorizationException(
        code: 'already-redeemed',
        message: 'Redeemed invitations cannot be revoked.',
      );
    }

    final revoked = invitation.copyWith(status: InvitationStatus.revoked);
    await _dataSource.saveInvitation(revoked);
    return revoked;
  }

  Future<MembershipModel> redeemInvitationCode({
    required String rawCode,
    required UserModel redeemingUser,
    DateTime? referenceTime,
  }) async {
    if (redeemingUser.uid.trim().isEmpty) {
      throw const RoleAuthorizationException(
        code: 'unauthenticated',
        message: 'You must be signed in to redeem an invitation code.',
      );
    }

    if (!InvitationCodeSecurity.isValidFormat(rawCode)) {
      throw const RoleAuthorizationException(
        code: 'invalid-invitation',
        message: 'Please enter a valid 4-digit invitation code.',
      );
    }

    final codeHash = InvitationCodeSecurity.hashCodeValue(rawCode);
    try {
      return await _dataSource.redeemInvitationAtomically(
        codeHash: codeHash,
        redeemingUser: redeemingUser,
        now: referenceTime ?? DateTime.now(),
      );
    } catch (error) {
      if (error is RoleAuthorizationException) rethrow;
      throw FirebaseAuthErrorMapper.map(error);
    }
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
