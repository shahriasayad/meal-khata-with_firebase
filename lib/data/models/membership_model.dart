import 'package:cloud_firestore/cloud_firestore.dart';

enum MemberRole {
  manager('manager'),
  member('member');

  const MemberRole(this.value);

  final String value;

  bool get isManager => this == MemberRole.manager;
  bool get isMember => this == MemberRole.member;

  static MemberRole fromValue(String? value) {
    final normalized = value?.trim().toLowerCase();
    for (final role in MemberRole.values) {
      if (role.value == normalized) {
        return role;
      }
    }
    return MemberRole.member;
  }
}

enum MembershipStatus {
  pending('pending'),
  active('active'),
  inactive('inactive'),
  removed('removed');

  const MembershipStatus(this.value);

  final String value;

  bool get isPending => this == MembershipStatus.pending;
  bool get isActive => this == MembershipStatus.active;

  static MembershipStatus fromValue(String? value) {
    final normalized = value?.trim().toLowerCase();
    for (final status in MembershipStatus.values) {
      if (status.value == normalized) {
        return status;
      }
    }
    return MembershipStatus.active;
  }
}

class MembershipModel {
  final String id;
  final String groupId;
  final String userId;
  final String displayName;
  final String? email;
  final MemberRole role;
  final MembershipStatus status;
  final int sortOrder;
  final String? invitedBy;
  final String? invitationId;
  final DateTime joinedAt;
  final DateTime updatedAt;

  const MembershipModel({
    required this.id,
    required this.groupId,
    required this.userId,
    required this.displayName,
    this.email,
    this.role = MemberRole.member,
    this.status = MembershipStatus.active,
    this.sortOrder = 0,
    this.invitedBy,
    this.invitationId,
    required this.joinedAt,
    required this.updatedAt,
  });

  bool get isManager => role.isManager && status.isActive;
  bool get isActive => status.isActive;
  bool get isPending => status.isPending;

  MembershipModel copyWith({
    String? groupId,
    String? userId,
    String? displayName,
    String? email,
    bool clearEmail = false,
    MemberRole? role,
    MembershipStatus? status,
    int? sortOrder,
    String? invitedBy,
    bool clearInvitedBy = false,
    String? invitationId,
    bool clearInvitationId = false,
    DateTime? joinedAt,
    DateTime? updatedAt,
  }) {
    return MembershipModel(
      id: id,
      groupId: groupId ?? this.groupId,
      userId: userId ?? this.userId,
      displayName: displayName ?? this.displayName,
      email: clearEmail ? null : (email ?? this.email),
      role: role ?? this.role,
      status: status ?? this.status,
      sortOrder: sortOrder ?? this.sortOrder,
      invitedBy: clearInvitedBy ? null : (invitedBy ?? this.invitedBy),
      invitationId: clearInvitationId
          ? null
          : (invitationId ?? this.invitationId),
      joinedAt: joinedAt ?? this.joinedAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'groupId': groupId,
    'userId': userId,
    'displayName': displayName,
    'email': email,
    'role': role.value,
    'status': status.value,
    'sortOrder': sortOrder,
    'invitedBy': invitedBy,
    'invitationId': invitationId,
    'joinedAt': joinedAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  Map<String, dynamic> toFirestore() => {
    'groupId': groupId,
    'userId': userId,
    'displayName': displayName,
    'email': email,
    'role': role.value,
    'status': status.value,
    'sortOrder': sortOrder,
    'invitedBy': invitedBy,
    'invitationId': invitationId,
    'joinedAt': Timestamp.fromDate(joinedAt),
    'updatedAt': Timestamp.fromDate(updatedAt),
  };

  factory MembershipModel.fromJson(
    Map<String, dynamic> json, {
    String? id,
    String? groupId,
  }) {
    final now = DateTime.now();
    final resolvedId = _parseString(id ?? json['id'] ?? json['userId']);
    final resolvedUserId = _parseString(json['userId']).isNotEmpty
        ? _parseString(json['userId'])
        : resolvedId;

    return MembershipModel(
      id: resolvedId,
      groupId: _parseString(groupId ?? json['groupId']),
      userId: resolvedUserId,
      displayName: _parseString(json['displayName']),
      email: _parseNullableString(json['email']),
      role: MemberRole.fromValue(json['role'] as String?),
      status: MembershipStatus.fromValue(json['status'] as String?),
      sortOrder: _parseInt(json['sortOrder']),
      invitedBy: _parseNullableString(json['invitedBy']),
      invitationId: _parseNullableString(json['invitationId']),
      joinedAt: _parseDateTime(json['joinedAt']) ?? now,
      updatedAt: _parseDateTime(json['updatedAt']) ?? now,
    );
  }

  factory MembershipModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    final parentGroupId = doc.reference.parent.parent?.id;
    return MembershipModel.fromJson(
      data,
      id: doc.id,
      groupId: (data['groupId'] as String?) ?? parentGroupId,
    );
  }

  static String _parseString(dynamic value) =>
      value is String ? value.trim() : '';

  static String? _parseNullableString(dynamic value) {
    if (value is! String) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
    return null;
  }
}
