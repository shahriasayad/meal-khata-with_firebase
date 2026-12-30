import 'package:cloud_firestore/cloud_firestore.dart';

import '../local/hive/hive_constants.dart';

enum GroupStatus {
  active('active'),
  inactive('inactive'),
  archived('archived');

  const GroupStatus(this.value);

  final String value;

  bool get isActive => this == GroupStatus.active;

  String get label {
    switch (this) {
      case GroupStatus.active:
        return 'Active';
      case GroupStatus.inactive:
        return 'Inactive';
      case GroupStatus.archived:
        return 'Archived';
    }
  }

  static GroupStatus fromValue(String? value) {
    final normalized = value?.trim().toLowerCase();
    for (final status in GroupStatus.values) {
      if (status.value == normalized) {
        return status;
      }
    }
    return GroupStatus.active;
  }
}

class GroupSettingsModel {
  final String groupId;
  final String currencySymbol;
  final List<String> expenseCategories;
  final bool allowFractionalMeals;
  final bool allowMemberJoinRequests;
  final String? activeInviteCode;
  final String updatedBy;
  final DateTime updatedAt;

  const GroupSettingsModel({
    required this.groupId,
    this.currencySymbol = '৳',
    this.expenseCategories = HiveConstants.defaultCategories,
    this.allowFractionalMeals = true,
    this.allowMemberJoinRequests = true,
    this.activeInviteCode,
    required this.updatedBy,
    required this.updatedAt,
  });

  factory GroupSettingsModel.defaults({
    required String groupId,
    required String managerUid,
    String currencySymbol = '৳',
    DateTime? timestamp,
  }) {
    return GroupSettingsModel(
      groupId: groupId,
      currencySymbol: currencySymbol.trim().isEmpty
          ? '৳'
          : currencySymbol.trim(),
      expenseCategories: List<String>.from(HiveConstants.defaultCategories),
      allowFractionalMeals: true,
      allowMemberJoinRequests: true,
      updatedBy: managerUid,
      updatedAt: timestamp ?? DateTime.now(),
    );
  }

  GroupSettingsModel copyWith({
    String? currencySymbol,
    List<String>? expenseCategories,
    bool? allowFractionalMeals,
    bool? allowMemberJoinRequests,
    String? activeInviteCode,
    bool clearActiveInviteCode = false,
    String? updatedBy,
    DateTime? updatedAt,
  }) {
    return GroupSettingsModel(
      groupId: groupId,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      expenseCategories: expenseCategories ?? this.expenseCategories,
      allowFractionalMeals: allowFractionalMeals ?? this.allowFractionalMeals,
      allowMemberJoinRequests:
          allowMemberJoinRequests ?? this.allowMemberJoinRequests,
      activeInviteCode: clearActiveInviteCode
          ? null
          : (activeInviteCode ?? this.activeInviteCode),
      updatedBy: updatedBy ?? this.updatedBy,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'groupId': groupId,
    'currencySymbol': currencySymbol,
    'expenseCategories': expenseCategories,
    'allowFractionalMeals': allowFractionalMeals,
    'allowMemberJoinRequests': allowMemberJoinRequests,
    'activeInviteCode': activeInviteCode,
    'updatedBy': updatedBy,
    'updatedAt': updatedAt.toIso8601String(),
  };

  Map<String, dynamic> toFirestore() => {
    'groupId': groupId,
    'currencySymbol': currencySymbol,
    'expenseCategories': expenseCategories,
    'allowFractionalMeals': allowFractionalMeals,
    'allowMemberJoinRequests': allowMemberJoinRequests,
    'activeInviteCode': activeInviteCode,
    'updatedBy': updatedBy,
    'updatedAt': Timestamp.fromDate(updatedAt),
  };

  factory GroupSettingsModel.fromJson(
    Map<String, dynamic> json, {
    String? groupId,
  }) {
    final now = DateTime.now();
    final rawCategories = json['expenseCategories'];
    final parsedCategories = rawCategories is List
        ? rawCategories
              .whereType<String>()
              .map((item) => item.trim())
              .where((item) => item.isNotEmpty)
              .toList()
        : <String>[];

    final parsedCurrency = _parseString(json['currencySymbol']);

    return GroupSettingsModel(
      groupId: _parseString(groupId ?? json['groupId']),
      currencySymbol: parsedCurrency.isEmpty ? '৳' : parsedCurrency,
      expenseCategories: parsedCategories.isEmpty
          ? List<String>.from(HiveConstants.defaultCategories)
          : parsedCategories,
      allowFractionalMeals: (json['allowFractionalMeals'] as bool?) ?? true,
      allowMemberJoinRequests:
          (json['allowMemberJoinRequests'] as bool?) ?? true,
      activeInviteCode: _parseNullableString(json['activeInviteCode']),
      updatedBy: _parseString(json['updatedBy']),
      updatedAt: _parseDateTime(json['updatedAt']) ?? now,
    );
  }

  factory GroupSettingsModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    final parentGroupId = doc.reference.parent.parent?.id;
    return GroupSettingsModel.fromJson(
      data,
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

  static DateTime? _parseDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
    return null;
  }
}

class GroupModel {
  final String id;
  final String name;
  final String managerUid;
  final String createdBy;
  final GroupStatus status;
  final int memberCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  const GroupModel({
    required this.id,
    required this.name,
    required this.managerUid,
    required this.createdBy,
    this.status = GroupStatus.active,
    this.memberCount = 1,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isActive => status.isActive;

  GroupModel copyWith({
    String? name,
    String? managerUid,
    GroupStatus? status,
    int? memberCount,
    DateTime? updatedAt,
  }) {
    return GroupModel(
      id: id,
      name: name ?? this.name,
      managerUid: managerUid ?? this.managerUid,
      createdBy: createdBy,
      status: status ?? this.status,
      memberCount: memberCount ?? this.memberCount,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'managerUid': managerUid,
    'createdBy': createdBy,
    'status': status.value,
    'memberCount': memberCount,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  Map<String, dynamic> toFirestore() => {
    'id': id,
    'name': name,
    'managerUid': managerUid,
    'createdBy': createdBy,
    'status': status.value,
    'memberCount': memberCount,
    'createdAt': Timestamp.fromDate(createdAt),
    'updatedAt': Timestamp.fromDate(updatedAt),
  };

  factory GroupModel.fromJson(Map<String, dynamic> json, {String? id}) {
    final now = DateTime.now();
    final parsedCreator = _parseString(json['createdBy']);
    final parsedManager = _parseString(json['managerUid']);
    final resolvedManager = parsedManager.isNotEmpty
        ? parsedManager
        : parsedCreator;
    final resolvedCreator = parsedCreator.isNotEmpty
        ? parsedCreator
        : resolvedManager;

    return GroupModel(
      id: _parseString(id ?? json['id']),
      name: _parseString(json['name']),
      managerUid: resolvedManager,
      createdBy: resolvedCreator,
      status: GroupStatus.fromValue(json['status'] as String?),
      memberCount: _parseInt(json['memberCount'], fallback: 1),
      createdAt: _parseDateTime(json['createdAt']) ?? now,
      updatedAt: _parseDateTime(json['updatedAt']) ?? now,
    );
  }

  factory GroupModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    return GroupModel.fromJson(data, id: doc.id);
  }

  static String _parseString(dynamic value) =>
      value is String ? value.trim() : '';

  static String? _parseNullableString(dynamic value) {
    if (value is! String) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static int _parseInt(dynamic value, {int fallback = 0}) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? fallback;
    return fallback;
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
    return null;
  }
}
