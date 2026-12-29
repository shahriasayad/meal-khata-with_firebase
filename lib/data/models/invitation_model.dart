import 'package:cloud_firestore/cloud_firestore.dart';

import 'membership_model.dart';

enum InvitationStatus {
  pending('pending'),
  accepted('accepted'),
  declined('declined'),
  revoked('revoked'),
  expired('expired');

  const InvitationStatus(this.value);

  final String value;

  bool get isPending => this == InvitationStatus.pending;

  static InvitationStatus fromValue(String? value) {
    final normalized = value?.trim().toLowerCase();
    for (final status in InvitationStatus.values) {
      if (status.value == normalized) {
        return status;
      }
    }
    return InvitationStatus.pending;
  }
}

class InvitationModel {
  final String id;
  final String groupId;
  final String groupName;
  final String invitedBy;
  final String invitedByName;
  final String? inviteeEmail;
  final String? inviteeUserId;
  final MemberRole role;
  final InvitationStatus status;
  final DateTime expiresAt;
  final DateTime createdAt;
  final DateTime? respondedAt;

  const InvitationModel({
    required this.id,
    required this.groupId,
    required this.groupName,
    required this.invitedBy,
    required this.invitedByName,
    this.inviteeEmail,
    this.inviteeUserId,
    this.role = MemberRole.member,
    this.status = InvitationStatus.pending,
    required this.expiresAt,
    required this.createdAt,
    this.respondedAt,
  });

  bool get isExpired => DateTime.now().isAfter(expiresAt);

  InvitationModel copyWith({
    InvitationStatus? status,
    String? inviteeUserId,
    DateTime? respondedAt,
  }) {
    return InvitationModel(
      id: id,
      groupId: groupId,
      groupName: groupName,
      invitedBy: invitedBy,
      invitedByName: invitedByName,
      inviteeEmail: inviteeEmail,
      inviteeUserId: inviteeUserId ?? this.inviteeUserId,
      role: role,
      status: status ?? this.status,
      expiresAt: expiresAt,
      createdAt: createdAt,
      respondedAt: respondedAt ?? this.respondedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'groupId': groupId,
    'groupName': groupName,
    'invitedBy': invitedBy,
    'invitedByName': invitedByName,
    'inviteeEmail': inviteeEmail,
    'inviteeUserId': inviteeUserId,
    'role': role.value,
    'status': status.value,
    'expiresAt': expiresAt.toIso8601String(),
    'createdAt': createdAt.toIso8601String(),
    'respondedAt': respondedAt?.toIso8601String(),
  };

  Map<String, dynamic> toFirestore() => {
    'groupId': groupId,
    'groupName': groupName,
    'invitedBy': invitedBy,
    'invitedByName': invitedByName,
    'inviteeEmail': inviteeEmail,
    'inviteeUserId': inviteeUserId,
    'role': role.value,
    'status': status.value,
    'expiresAt': Timestamp.fromDate(expiresAt),
    'createdAt': Timestamp.fromDate(createdAt),
    'respondedAt': respondedAt == null
        ? null
        : Timestamp.fromDate(respondedAt!),
  };

  factory InvitationModel.fromJson(Map<String, dynamic> json, {String? id}) {
    final now = DateTime.now();
    return InvitationModel(
      id: _parseString(id ?? json['id']),
      groupId: _parseString(json['groupId']),
      groupName: _parseString(json['groupName']),
      invitedBy: _parseString(json['invitedBy']),
      invitedByName: _parseString(json['invitedByName']),
      inviteeEmail: _parseNullableString(json['inviteeEmail'])?.toLowerCase(),
      inviteeUserId: _parseNullableString(json['inviteeUserId']),
      role: MemberRole.fromValue(json['role'] as String?),
      status: InvitationStatus.fromValue(json['status'] as String?),
      expiresAt:
          _parseDateTime(json['expiresAt']) ?? now.add(const Duration(days: 7)),
      createdAt: _parseDateTime(json['createdAt']) ?? now,
      respondedAt: _parseDateTime(json['respondedAt']),
    );
  }

  factory InvitationModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    return InvitationModel.fromJson(data, id: doc.id);
  }

  static String _parseString(dynamic value) =>
      value is String ? value.trim() : '';

  static String? _parseNullableString(dynamic value) {
    if (value is! String) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
    return null;
  }
}
