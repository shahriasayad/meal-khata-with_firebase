import 'package:cloud_firestore/cloud_firestore.dart';

enum InvitationStatus {
  active('active'),
  redeemed('redeemed'),
  expired('expired'),
  revoked('revoked');

  const InvitationStatus(this.value);

  final String value;

  bool get isActive => this == InvitationStatus.active;
  bool get isRedeemed => this == InvitationStatus.redeemed;
  bool get isExpiredStatus => this == InvitationStatus.expired;
  bool get isRevoked => this == InvitationStatus.revoked;

  String get label {
    switch (this) {
      case InvitationStatus.active:
        return 'Active';
      case InvitationStatus.redeemed:
        return 'Redeemed';
      case InvitationStatus.expired:
        return 'Expired';
      case InvitationStatus.revoked:
        return 'Revoked';
    }
  }

  static InvitationStatus fromValue(String? value) {
    final normalized = value?.trim().toLowerCase();
    if (normalized == 'pending') return InvitationStatus.active;
    if (normalized == 'accepted') return InvitationStatus.redeemed;
    for (final status in InvitationStatus.values) {
      if (status.value == normalized) {
        return status;
      }
    }
    return InvitationStatus.active;
  }
}

class GeneratedInvitationResult {
  final InvitationModel invitation;
  final String plainTextCode;

  const GeneratedInvitationResult({
    required this.invitation,
    required this.plainTextCode,
  });
}

class InvitationModel {
  final String id;
  final String codeHash;
  final String? code;
  final String codeHint;
  final String groupId;
  final String groupName;
  final String createdBy;
  final String createdByName;
  final String? inviteeEmail;
  final bool requiresApproval;
  final DateTime createdAt;
  final DateTime expiresAt;
  final InvitationStatus status;
  final String? redeemedByUid;
  final String? redeemedByName;
  final DateTime? redeemedAt;

  const InvitationModel({
    required this.id,
    required this.codeHash,
    this.code,
    this.codeHint = '••••',
    required this.groupId,
    this.groupName = '',
    required this.createdBy,
    this.createdByName = '',
    this.inviteeEmail,
    this.requiresApproval = true,
    required this.createdAt,
    required this.expiresAt,
    this.status = InvitationStatus.active,
    this.redeemedByUid,
    this.redeemedByName,
    this.redeemedAt,
  });

  bool isExpiredAt([DateTime? referenceTime]) =>
      (referenceTime ?? DateTime.now()).isAfter(expiresAt);

  InvitationStatus effectiveStatus([DateTime? referenceTime]) {
    if (status == InvitationStatus.active && isExpiredAt(referenceTime)) {
      return InvitationStatus.expired;
    }
    return status;
  }

  bool canBeRedeemed([DateTime? referenceTime]) {
    return status == InvitationStatus.active &&
        redeemedByUid == null &&
        !isExpiredAt(referenceTime);
  }

  InvitationModel copyWith({
    InvitationStatus? status,
    String? redeemedByUid,
    String? redeemedByName,
    DateTime? redeemedAt,
  }) {
    return InvitationModel(
      id: id,
      codeHash: codeHash,
      code: code,
      codeHint: codeHint,
      groupId: groupId,
      groupName: groupName,
      createdBy: createdBy,
      createdByName: createdByName,
      inviteeEmail: inviteeEmail,
      requiresApproval: requiresApproval,
      createdAt: createdAt,
      expiresAt: expiresAt,
      status: status ?? this.status,
      redeemedByUid: redeemedByUid ?? this.redeemedByUid,
      redeemedByName: redeemedByName ?? this.redeemedByName,
      redeemedAt: redeemedAt ?? this.redeemedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'codeHash': codeHash,
    'code': code,
    'codeHint': codeHint,
    'groupId': groupId,
    'groupName': groupName,
    'createdBy': createdBy,
    'createdByName': createdByName,
    'inviteeEmail': inviteeEmail,
    'requiresApproval': requiresApproval,
    'createdAt': createdAt.toIso8601String(),
    'expiresAt': expiresAt.toIso8601String(),
    'status': status.value,
    'redeemedByUid': redeemedByUid,
    'redeemedByName': redeemedByName,
    'redeemedAt': redeemedAt?.toIso8601String(),
  };

  Map<String, dynamic> toFirestore() => {
    'id': id,
    'codeHash': codeHash,
    'code': code,
    'codeHint': codeHint,
    'groupId': groupId,
    'groupName': groupName,
    'createdBy': createdBy,
    'createdByName': createdByName,
    'inviteeEmail': inviteeEmail,
    'requiresApproval': requiresApproval,
    'createdAt': Timestamp.fromDate(createdAt),
    'expiresAt': Timestamp.fromDate(expiresAt),
    'status': status.value,
    'redeemedByUid': redeemedByUid,
    'redeemedByName': redeemedByName,
    'redeemedAt': redeemedAt == null ? null : Timestamp.fromDate(redeemedAt!),
  };

  factory InvitationModel.fromJson(Map<String, dynamic> json, {String? id}) {
    final now = DateTime.now();
    final resolvedId = _parseString(id ?? json['id'] ?? json['codeHash']);
    final resolvedHash = _parseString(json['codeHash']).isNotEmpty
        ? _parseString(json['codeHash'])
        : resolvedId;
    final resolvedCreator = _parseString(json['createdBy']).isNotEmpty
        ? _parseString(json['createdBy'])
        : _parseString(json['invitedBy']);
    final resolvedCreatorName = _parseString(json['createdByName']).isNotEmpty
        ? _parseString(json['createdByName'])
        : _parseString(json['invitedByName']);

    return InvitationModel(
      id: resolvedId,
      codeHash: resolvedHash,
      code: _parseNullableString(json['code']),
      codeHint: _parseString(json['codeHint']).isNotEmpty
          ? _parseString(json['codeHint'])
          : '••••',
      groupId: _parseString(json['groupId']),
      groupName: _parseString(json['groupName']),
      createdBy: resolvedCreator,
      createdByName: resolvedCreatorName,
      inviteeEmail: _parseNullableString(json['inviteeEmail'])?.toLowerCase(),
      requiresApproval: (json['requiresApproval'] as bool?) ?? true,
      createdAt: _parseDateTime(json['createdAt']) ?? now,
      expiresAt:
          _parseDateTime(json['expiresAt']) ?? now.add(const Duration(days: 7)),
      status: InvitationStatus.fromValue(json['status'] as String?),
      redeemedByUid: _parseNullableString(json['redeemedByUid']),
      redeemedByName: _parseNullableString(json['redeemedByName']),
      redeemedAt: _parseDateTime(json['redeemedAt'] ?? json['respondedAt']),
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
