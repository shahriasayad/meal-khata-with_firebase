import 'package:cloud_firestore/cloud_firestore.dart';

class NoticeReply {
  final String id;
  final String authorId;
  final String authorName;
  final String authorRole;
  final String message;
  final DateTime createdAt;

  const NoticeReply({
    required this.id,
    required this.authorId,
    required this.authorName,
    this.authorRole = 'member',
    required this.message,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'authorId': authorId,
    'authorName': authorName,
    'authorRole': authorRole,
    'message': message,
    'createdAt': createdAt.toIso8601String(),
  };

  factory NoticeReply.fromJson(Map<String, dynamic> json) => NoticeReply(
    id: (json['id'] as String?) ?? '',
    authorId: (json['authorId'] as String?) ?? '',
    authorName: (json['authorName'] as String?)?.trim().isNotEmpty == true
        ? (json['authorName'] as String).trim()
        : 'Member',
    authorRole: (json['authorRole'] as String?) ?? 'member',
    message: (json['message'] as String?) ?? '',
    createdAt: _parseDateTime(json['createdAt']) ?? DateTime.now(),
  );

  static DateTime? _parseDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
    return null;
  }
}

class Note {
  final String id;
  final String? groupId;
  final String title;
  final String content;
  final String authorId;
  final String authorName;
  final String authorRole;
  final bool isPinned;
  final List<NoticeReply> replies;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Note({
    required this.id,
    this.groupId,
    required this.title,
    required this.content,
    this.authorId = '',
    this.authorName = '',
    this.authorRole = 'member',
    this.isPinned = false,
    this.replies = const <NoticeReply>[],
    required this.createdAt,
    required this.updatedAt,
  });

  Note copyWith({
    String? groupId,
    String? title,
    String? content,
    String? authorId,
    String? authorName,
    String? authorRole,
    bool? isPinned,
    List<NoticeReply>? replies,
    DateTime? updatedAt,
  }) {
    return Note(
      id: id,
      groupId: groupId ?? this.groupId,
      title: title ?? this.title,
      content: content ?? this.content,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      authorRole: authorRole ?? this.authorRole,
      isPinned: isPinned ?? this.isPinned,
      replies: replies ?? this.replies,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'groupId': groupId,
    'title': title,
    'content': content,
    'authorId': authorId,
    'authorName': authorName,
    'authorRole': authorRole,
    'isPinned': isPinned,
    'replies': replies.map((r) => r.toJson()).toList(),
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  Map<String, dynamic> toFirestore({required String groupId}) => {
    'id': id,
    'groupId': groupId,
    'title': title,
    'content': content,
    'authorId': authorId,
    'authorName': authorName,
    'authorRole': authorRole,
    'isPinned': isPinned,
    'replies': replies.map((r) => r.toJson()).toList(),
    'createdAt': Timestamp.fromDate(createdAt),
    'updatedAt': Timestamp.fromDate(updatedAt),
  };

  factory Note.fromJson(Map<String, dynamic> json, {String? id}) {
    final rawReplies = json['replies'];
    final parsedReplies = rawReplies is List
        ? rawReplies
              .whereType<Map>()
              .map((e) => NoticeReply.fromJson(Map<String, dynamic>.from(e)))
              .toList()
        : <NoticeReply>[];

    return Note(
      id: (id ?? json['id'] as String?) ?? '',
      groupId: json['groupId'] as String?,
      title: (json['title'] as String?)?.trim().isNotEmpty == true
          ? json['title'] as String
          : 'Announcement',
      content: (json['content'] as String?) ?? '',
      authorId: (json['authorId'] as String?) ?? '',
      authorName: (json['authorName'] as String?) ?? '',
      authorRole: (json['authorRole'] as String?) ?? 'member',
      isPinned: (json['isPinned'] as bool?) ?? false,
      replies: parsedReplies,
      createdAt:
          NoticeReply._parseDateTime(json['createdAt']) ?? DateTime.now(),
      updatedAt:
          NoticeReply._parseDateTime(json['updatedAt']) ?? DateTime.now(),
    );
  }

  factory Note.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    return Note.fromJson(data, id: doc.id);
  }
}
