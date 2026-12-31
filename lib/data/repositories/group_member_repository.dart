import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/membership_model.dart';
import '../models/mess_models.dart';
import '../remote/firebase/app_firebase_service.dart';
import '../remote/firebase/firebase_auth_error_mapper.dart';
import 'role_repository.dart';

abstract class GroupMemberDataSource {
  bool get isAvailable;

  String generateMemberId(String groupId);

  Stream<List<MembershipModel>> watchGroupMembers(String groupId);

  Future<void> saveMember(MembershipModel membership);

  Future<void> updateMemberName({
    required String groupId,
    required String memberId,
    required String displayName,
    required DateTime now,
  });

  Future<void> deleteMember({
    required String groupId,
    required String memberId,
  });

  Future<void> reorderMembers({
    required String groupId,
    required List<String> orderedMemberIds,
    required DateTime now,
  });
}

class FirestoreGroupMemberDataSource implements GroupMemberDataSource {
  FirestoreGroupMemberDataSource({AppFirebaseService? firebaseService})
    : _firebaseService = firebaseService ?? AppFirebaseService.instance;

  final AppFirebaseService _firebaseService;

  @override
  bool get isAvailable => _firebaseService.isInitialized;

  @override
  String generateMemberId(String groupId) =>
      _firebaseService.groupMembersCollection(groupId).doc().id;

  @override
  Stream<List<MembershipModel>> watchGroupMembers(String groupId) {
    return _firebaseService
        .typedGroupMembersCollection(groupId)
        .snapshots()
        .map((snap) => snap.docs.map((doc) => doc.data()).toList());
  }

  @override
  Future<void> saveMember(MembershipModel membership) async {
    await _firebaseService
        .typedGroupMemberDoc(membership.groupId, membership.userId)
        .set(membership);
  }

  @override
  Future<void> updateMemberName({
    required String groupId,
    required String memberId,
    required String displayName,
    required DateTime now,
  }) async {
    await _firebaseService.groupMemberDoc(groupId, memberId).update({
      'displayName': displayName,
      'updatedAt': Timestamp.fromDate(now),
    });
  }

  @override
  Future<void> deleteMember({
    required String groupId,
    required String memberId,
  }) async {
    await _firebaseService.groupMemberDoc(groupId, memberId).delete();
  }

  @override
  Future<void> reorderMembers({
    required String groupId,
    required List<String> orderedMemberIds,
    required DateTime now,
  }) async {
    if (orderedMemberIds.isEmpty) return;
    final batch = _firebaseService.batch();
    final ts = Timestamp.fromDate(now);
    for (int i = 0; i < orderedMemberIds.length; i++) {
      batch.update(
        _firebaseService.groupMemberDoc(groupId, orderedMemberIds[i]),
        {'sortOrder': i, 'updatedAt': ts},
      );
    }
    await batch.commit();
  }
}

/// Active Firestore source of truth for per-group members (`groups/{groupId}/members`).
class GroupMemberRepository {
  GroupMemberRepository({
    GroupMemberDataSource? dataSource,
    AppFirebaseService? firebaseService,
  }) : _dataSource =
           dataSource ??
           FirestoreGroupMemberDataSource(firebaseService: firebaseService);

  final GroupMemberDataSource _dataSource;

  bool get isAvailable => _dataSource.isAvailable;

  Stream<List<MembershipModel>> watchGroupMemberships({
    required String groupId,
  }) {
    final trimmed = groupId.trim();
    if (!_dataSource.isAvailable || trimmed.isEmpty) {
      return Stream<List<MembershipModel>>.value(const <MembershipModel>[]);
    }
    return _dataSource.watchGroupMembers(trimmed).map((memberships) {
      final filtered =
          memberships
              .where(
                (m) =>
                    m.groupId == trimmed &&
                    m.status != MembershipStatus.removed &&
                    m.status != MembershipStatus.pending,
              )
              .toList()
            ..sort((a, b) {
              final orderCmp = a.sortOrder.compareTo(b.sortOrder);
              if (orderCmp != 0) return orderCmp;
              return a.displayName.toLowerCase().compareTo(
                b.displayName.toLowerCase(),
              );
            });
      return filtered;
    });
  }

  Stream<List<Member>> watchGroupMembers({required String groupId}) {
    return watchGroupMemberships(groupId: groupId).map(
      (items) => items
          .map((m) => Member(id: m.userId, name: m.displayName))
          .toList(),
    );
  }

  Future<Member> addMember({
    required String groupId,
    required String managerUid,
    required bool isAuthorizedManager,
    required String name,
    required int sortOrder,
  }) async {
    _requireManagerWrite(
      groupId: groupId,
      managerUid: managerUid,
      isAuthorizedManager: isAuthorizedManager,
    );
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw const RoleAuthorizationException(
        code: 'invalid-member',
        message: 'Member name is required.',
      );
    }
    final trimmedGroup = groupId.trim();
    final now = DateTime.now();
    final memberId = _dataSource.generateMemberId(trimmedGroup);
    final membership = MembershipModel(
      id: memberId,
      groupId: trimmedGroup,
      userId: memberId,
      displayName: trimmedName,
      role: MemberRole.member,
      status: MembershipStatus.active,
      sortOrder: sortOrder,
      invitedBy: managerUid.trim(),
      joinedAt: now,
      updatedAt: now,
    );
    try {
      await _dataSource.saveMember(membership);
      return Member(id: memberId, name: trimmedName);
    } catch (error) {
      if (error is RoleAuthorizationException) rethrow;
      throw FirebaseAuthErrorMapper.map(error);
    }
  }

  Future<void> updateMember({
    required String groupId,
    required String managerUid,
    required bool isAuthorizedManager,
    required String memberId,
    required String name,
  }) async {
    _requireManagerWrite(
      groupId: groupId,
      managerUid: managerUid,
      isAuthorizedManager: isAuthorizedManager,
    );
    final trimmedName = name.trim();
    if (memberId.trim().isEmpty || trimmedName.isEmpty) {
      throw const RoleAuthorizationException(
        code: 'invalid-member',
        message: 'Member ID and name are required.',
      );
    }
    try {
      await _dataSource.updateMemberName(
        groupId: groupId.trim(),
        memberId: memberId.trim(),
        displayName: trimmedName,
        now: DateTime.now(),
      );
    } catch (error) {
      if (error is RoleAuthorizationException) rethrow;
      throw FirebaseAuthErrorMapper.map(error);
    }
  }

  Future<void> deleteMember({
    required String groupId,
    required String managerUid,
    required bool isAuthorizedManager,
    required String memberId,
  }) async {
    _requireManagerWrite(
      groupId: groupId,
      managerUid: managerUid,
      isAuthorizedManager: isAuthorizedManager,
    );
    if (memberId.trim() == managerUid.trim()) {
      throw const RoleAuthorizationException(
        code: 'cannot-delete-self',
        message: 'Manager cannot remove themselves from the group.',
      );
    }
    try {
      await _dataSource.deleteMember(
        groupId: groupId.trim(),
        memberId: memberId.trim(),
      );
    } catch (error) {
      if (error is RoleAuthorizationException) rethrow;
      throw FirebaseAuthErrorMapper.map(error);
    }
  }

  Future<void> reorderMembers({
    required String groupId,
    required String managerUid,
    required bool isAuthorizedManager,
    required List<String> orderedMemberIds,
  }) async {
    _requireManagerWrite(
      groupId: groupId,
      managerUid: managerUid,
      isAuthorizedManager: isAuthorizedManager,
    );
    try {
      await _dataSource.reorderMembers(
        groupId: groupId.trim(),
        orderedMemberIds: orderedMemberIds,
        now: DateTime.now(),
      );
    } catch (error) {
      if (error is RoleAuthorizationException) rethrow;
      throw FirebaseAuthErrorMapper.map(error);
    }
  }

  void _requireManagerWrite({
    required String groupId,
    required String managerUid,
    required bool isAuthorizedManager,
  }) {
    if (!isAuthorizedManager || managerUid.trim().isEmpty) {
      throw const RoleAuthorizationException(
        code: 'permission-denied',
        message: 'Only an authorized Manager can modify group members.',
      );
    }
    if (groupId.trim().isEmpty) {
      throw const RoleAuthorizationException(
        code: 'no-active-group',
        message: 'No active Firestore group selected.',
      );
    }
    if (!_dataSource.isAvailable) {
      throw const RoleAuthorizationException(
        code: 'firebase-unavailable',
        message: 'Firestore is not initialized.',
      );
    }
  }
}
