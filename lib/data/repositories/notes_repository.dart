import 'package:cloud_firestore/cloud_firestore.dart';

import '../local/hive/hive_service.dart';
import '../models/note_model.dart';
import '../remote/firebase/app_firebase_service.dart';
import '../remote/firebase/firebase_auth_error_mapper.dart';
import '../remote/firebase/firebase_constants.dart';

abstract class NoticeDataSource {
  bool get isAvailable;

  String generateNoticeId(String groupId);

  Stream<List<Note>> watchGroupNotices(String groupId);

  Future<void> saveNotice({required String groupId, required Note notice});

  Future<void> addReply({
    required String groupId,
    required String noticeId,
    required NoticeReply reply,
    required DateTime now,
  });

  Future<void> togglePin({
    required String groupId,
    required String noticeId,
    required bool isPinned,
    required DateTime now,
  });

  Future<void> deleteNotice({
    required String groupId,
    required String noticeId,
  });
}

class NoticePage {
  final List<Note> items;
  final Object? lastCursor;
  final bool hasMore;

  const NoticePage({
    required this.items,
    this.lastCursor,
    required this.hasMore,
  });
}

abstract class PaginatedNoticeDataSource implements NoticeDataSource {
  Future<NoticePage> fetchGroupNoticesPage(
    String groupId, {
    int limit = 20,
    Object? startAfterCursor,
  });

  Future<void> updateNoticeFields({
    required String groupId,
    required String noticeId,
    required String title,
    required String content,
    required bool isPinned,
    required DateTime now,
  });
}

class FirestoreNoticeDataSource implements PaginatedNoticeDataSource {
  FirestoreNoticeDataSource({AppFirebaseService? firebaseService})
    : _firebaseService = firebaseService ?? AppFirebaseService.instance;

  final AppFirebaseService _firebaseService;

  @override
  bool get isAvailable => _firebaseService.isInitialized;

  @override
  String generateNoticeId(String groupId) =>
      _firebaseService.groupNotesCollection(groupId).doc().id;

  @override
  Stream<List<Note>> watchGroupNotices(String groupId) {
    return _firebaseService
        .groupNotesCollection(groupId)
        .orderBy(FirebaseConstants.fieldUpdatedAt, descending: true)
        .limit(50)
        .snapshots()
        .map((snap) => snap.docs.map(Note.fromFirestore).toList());
  }

  @override
  Future<NoticePage> fetchGroupNoticesPage(
    String groupId, {
    int limit = 20,
    Object? startAfterCursor,
  }) async {
    Query<Map<String, dynamic>> query = _firebaseService
        .groupNotesCollection(groupId)
        .orderBy(FirebaseConstants.fieldUpdatedAt, descending: true)
        .limit(limit);
    if (startAfterCursor is DocumentSnapshot) {
      query = query.startAfterDocument(startAfterCursor);
    }
    final snap = await query.get();
    final items = snap.docs.map(Note.fromFirestore).toList();
    return NoticePage(
      items: items,
      lastCursor: snap.docs.isEmpty ? null : snap.docs.last,
      hasMore: snap.docs.length >= limit,
    );
  }

  @override
  Future<void> updateNoticeFields({
    required String groupId,
    required String noticeId,
    required String title,
    required String content,
    required bool isPinned,
    required DateTime now,
  }) async {
    await _firebaseService
        .groupNoteDoc(groupId, noticeId)
        .update(<String, dynamic>{
          'title': title,
          'content': content,
          'isPinned': isPinned,
          FirebaseConstants.fieldUpdatedAt: Timestamp.fromDate(now),
        });
  }

  @override
  Future<void> saveNotice({
    required String groupId,
    required Note notice,
  }) async {
    await _firebaseService
        .groupNoteDoc(groupId, notice.id)
        .set(notice.toFirestore(groupId: groupId));
  }

  @override
  Future<void> addReply({
    required String groupId,
    required String noticeId,
    required NoticeReply reply,
    required DateTime now,
  }) async {
    await _firebaseService.groupNoteDoc(groupId, noticeId).update(<String, dynamic>{
      'replies': FieldValue.arrayUnion(<Map<String, dynamic>>[reply.toJson()]),
      FirebaseConstants.fieldUpdatedAt: Timestamp.fromDate(now),
    });
  }

  @override
  Future<void> togglePin({
    required String groupId,
    required String noticeId,
    required bool isPinned,
    required DateTime now,
  }) async {
    await _firebaseService.groupNoteDoc(groupId, noticeId).update(<String, dynamic>{
      'isPinned': isPinned,
      FirebaseConstants.fieldUpdatedAt: Timestamp.fromDate(now),
    });
  }

  @override
  Future<void> deleteNotice({
    required String groupId,
    required String noticeId,
  }) async {
    await _firebaseService.groupNoteDoc(groupId, noticeId).delete();
  }
}

class NotesRepository {
  NotesRepository({
    HiveService? hiveService,
    NoticeDataSource? noticeDataSource,
    AppFirebaseService? firebaseService,
  }) : _hiveService = hiveService ?? HiveService.instance,
       _noticeDataSource =
           noticeDataSource ??
           FirestoreNoticeDataSource(firebaseService: firebaseService);

  final HiveService _hiveService;
  final NoticeDataSource _noticeDataSource;

  bool get isFirestoreAvailable => _noticeDataSource.isAvailable;

  String generateNoticeId(String groupId) =>
      _noticeDataSource.generateNoticeId(groupId);

  Stream<List<Note>> watchGroupNotices(String groupId) {
    final trimmed = groupId.trim();
    if (!_noticeDataSource.isAvailable || trimmed.isEmpty) {
      return Stream<List<Note>>.value(const <Note>[]);
    }
    return _noticeDataSource.watchGroupNotices(trimmed);
  }

  Future<NoticePage> fetchGroupNoticesPage({
    required String groupId,
    int limit = 20,
    Object? startAfterCursor,
  }) async {
    final trimmed = groupId.trim();
    if (!_noticeDataSource.isAvailable || trimmed.isEmpty) {
      return const NoticePage(items: <Note>[], hasMore: false);
    }
    try {
      if (_noticeDataSource is PaginatedNoticeDataSource) {
        return await _noticeDataSource.fetchGroupNoticesPage(
          trimmed,
          limit: limit,
          startAfterCursor: startAfterCursor,
        );
      }
      final all = await _noticeDataSource.watchGroupNotices(trimmed).first;
      final startIndex = startAfterCursor is int ? startAfterCursor : 0;
      if (startIndex >= all.length) {
        return const NoticePage(items: <Note>[], hasMore: false);
      }
      final endIndex = (startIndex + limit).clamp(0, all.length);
      return NoticePage(
        items: all.sublist(startIndex, endIndex),
        lastCursor: endIndex < all.length ? endIndex : null,
        hasMore: endIndex < all.length,
      );
    } catch (error) {
      throw FirebaseAuthErrorMapper.map(error);
    }
  }

  Future<void> saveNotice({
    required String groupId,
    required Note notice,
  }) async {
    try {
      await _noticeDataSource.saveNotice(groupId: groupId, notice: notice);
    } catch (error) {
      throw FirebaseAuthErrorMapper.map(error);
    }
  }

  /// Partially updates an existing notice's headline, content, and pin state
  /// without overwriting concurrent replies.
  Future<void> updateNotice({
    required String groupId,
    required Note notice,
    Note? previous,
  }) async {
    if (previous != null &&
        previous.title == notice.title &&
        previous.content == notice.content &&
        previous.isPinned == notice.isPinned) {
      return;
    }
    try {
      if (_noticeDataSource is PaginatedNoticeDataSource) {
        await _noticeDataSource.updateNoticeFields(
          groupId: groupId,
          noticeId: notice.id,
          title: notice.title,
          content: notice.content,
          isPinned: notice.isPinned,
          now: notice.updatedAt,
        );
        return;
      }
      await _noticeDataSource.saveNotice(groupId: groupId, notice: notice);
    } catch (error) {
      throw FirebaseAuthErrorMapper.map(error);
    }
  }

  Future<void> addReply({
    required String groupId,
    required String noticeId,
    required NoticeReply reply,
  }) async {
    try {
      await _noticeDataSource.addReply(
        groupId: groupId,
        noticeId: noticeId,
        reply: reply,
        now: DateTime.now(),
      );
    } catch (error) {
      throw FirebaseAuthErrorMapper.map(error);
    }
  }

  Future<void> togglePin({
    required String groupId,
    required String noticeId,
    required bool isPinned,
  }) async {
    try {
      await _noticeDataSource.togglePin(
        groupId: groupId,
        noticeId: noticeId,
        isPinned: isPinned,
        now: DateTime.now(),
      );
    } catch (error) {
      throw FirebaseAuthErrorMapper.map(error);
    }
  }

  Future<void> deleteNotice({
    required String groupId,
    required String noticeId,
  }) async {
    try {
      await _noticeDataSource.deleteNotice(
        groupId: groupId,
        noticeId: noticeId,
      );
    } catch (error) {
      throw FirebaseAuthErrorMapper.map(error);
    }
  }

  List<Note> get notes => _hiveService.rawNotes;

  set notes(List<Note> value) => _hiveService.rawNotes = value;
}
