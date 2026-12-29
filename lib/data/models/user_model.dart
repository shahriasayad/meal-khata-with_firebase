import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String displayName;
  final String email;
  final String? phoneNumber;
  final String? photoUrl;
  final String? activeGroupId;
  final List<String> groupIds;
  final DateTime createdAt;
  final DateTime updatedAt;

  const UserModel({
    required this.uid,
    required this.displayName,
    required this.email,
    this.phoneNumber,
    this.photoUrl,
    this.activeGroupId,
    this.groupIds = const <String>[],
    required this.createdAt,
    required this.updatedAt,
  });

  UserModel copyWith({
    String? displayName,
    String? email,
    String? phoneNumber,
    bool clearPhoneNumber = false,
    String? photoUrl,
    bool clearPhotoUrl = false,
    String? activeGroupId,
    bool clearActiveGroupId = false,
    List<String>? groupIds,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      uid: uid,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      phoneNumber: clearPhoneNumber ? null : (phoneNumber ?? this.phoneNumber),
      photoUrl: clearPhotoUrl ? null : (photoUrl ?? this.photoUrl),
      activeGroupId: clearActiveGroupId
          ? null
          : (activeGroupId ?? this.activeGroupId),
      groupIds: groupIds ?? this.groupIds,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'uid': uid,
    'displayName': displayName,
    'email': email,
    'phoneNumber': phoneNumber,
    'photoUrl': photoUrl,
    'activeGroupId': activeGroupId,
    'groupIds': groupIds,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  Map<String, dynamic> toFirestore() => {
    'uid': uid,
    'displayName': displayName,
    'email': email,
    'phoneNumber': phoneNumber,
    'photoUrl': photoUrl,
    'activeGroupId': activeGroupId,
    'groupIds': groupIds,
    'createdAt': Timestamp.fromDate(createdAt),
    'updatedAt': Timestamp.fromDate(updatedAt),
  };

  factory UserModel.fromJson(Map<String, dynamic> json, {String? id}) {
    final now = DateTime.now();
    final rawGroupIds = json['groupIds'];

    return UserModel(
      uid: _parseString(id ?? json['uid']),
      displayName: _parseString(json['displayName']),
      email: _parseString(json['email']),
      phoneNumber: _parseNullableString(json['phoneNumber']),
      photoUrl: _parseNullableString(json['photoUrl']),
      activeGroupId: _parseNullableString(json['activeGroupId']),
      groupIds: rawGroupIds is List
          ? rawGroupIds.whereType<String>().toList()
          : const <String>[],
      createdAt: _parseDateTime(json['createdAt']) ?? now,
      updatedAt: _parseDateTime(json['updatedAt']) ?? now,
    );
  }

  factory UserModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    return UserModel.fromJson(data, id: doc.id);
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
