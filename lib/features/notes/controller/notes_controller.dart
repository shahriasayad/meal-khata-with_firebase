import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/utils/app_easy_loading.dart';
import '../../../data/models/note_model.dart';
import '../../../data/remote/firebase/firebase_auth_error_mapper.dart';
import '../../../data/repositories/notes_repository.dart';
import '../../auth/view_models/auth_view_model.dart';

class NotesController extends GetxController {
  NotesController({NotesRepository? repository})
    : _repository = repository ?? NotesRepository();

  final NotesRepository _repository;
  final notes = <Note>[].obs;
  final isLoading = false.obs;
  final isBusy = false.obs;

  final titleController = TextEditingController();
  final contentController = TextEditingController();
  final replyController = TextEditingController();
  final pinOnSave = false.obs;

  StreamSubscription<List<Note>>? _subscription;
  Worker? _groupWorker;
  String? _boundGroupId;

  static NotesController get instance => Get.isRegistered<NotesController>()
      ? Get.find<NotesController>()
      : Get.put(NotesController());

  static void reloadIfRegistered() {
    if (Get.isRegistered<NotesController>()) {
      Get.find<NotesController>().reload();
    }
  }

  AuthViewModel? get _authVm =>
      Get.isRegistered<AuthViewModel>() ? Get.find<AuthViewModel>() : null;

  String? get activeGroupId => _authVm?.activeGroup.value?.id;
  bool get isManager => _authVm?.isManager ?? false;
  String get currentUserId => _authVm?.currentUser.value?.uid ?? '';
  String get currentUserName => _authVm?.displayName ?? 'Member';
  String get currentUserRole => isManager ? 'manager' : 'member';

  bool get isUsingFirestore =>
      _boundGroupId != null && _repository.isFirestoreAvailable;

  bool canEditOrDelete(Note notice) {
    if (isManager) return true;
    if (!isUsingFirestore) return true;
    return notice.authorId.isNotEmpty && notice.authorId == currentUserId;
  }

  @override
  void onInit() {
    super.onInit();
    reload();
    _attachGroupStream();
  }

  void _attachGroupStream() {
    final authVm = _authVm;
    if (authVm == null) return;
    _bindToGroup(authVm.activeGroup.value?.id);
    _groupWorker = ever(authVm.activeGroup, (group) {
      _bindToGroup(group?.id);
    });
  }

  void _bindToGroup(String? groupId) {
    final normalized = groupId?.trim();
    if (normalized == null ||
        normalized.isEmpty ||
        !_repository.isFirestoreAvailable) {
      final wasBound = _boundGroupId != null;
      _subscription?.cancel();
      _subscription = null;
      _boundGroupId = null;
      isLoading.value = false;
      if (wasBound) {
        reload();
      }
      return;
    }

    if (_boundGroupId == normalized && _subscription != null) {
      return;
    }

    _subscription?.cancel();
    _boundGroupId = normalized;
    isLoading.value = true;

    _subscription = _repository
        .watchGroupNotices(normalized)
        .listen(
          (items) {
            if (_boundGroupId != normalized) return;
            notes.assignAll(_sortNotices(items));
            isLoading.value = false;
          },
          onError: (_) {
            if (_boundGroupId != normalized) return;
            isLoading.value = false;
          },
        );
  }

  void reload() {
    if (isUsingFirestore) return;
    notes.value = _sortNotices(List<Note>.from(_repository.notes));
  }

  void prepareEditor(Note? notice) {
    titleController.text = notice?.title ?? '';
    contentController.text = notice?.content ?? '';
    pinOnSave.value = notice?.isPinned ?? false;
  }

  void setPinOnSave(bool value) {
    if (!isManager) return;
    pinOnSave.value = value;
  }

  void prepareReply() {
    replyController.clear();
  }

  Future<bool> saveAnnouncement({Note? existing}) async {
    final title = titleController.text.trim();
    final content = contentController.text.trim();
    if (title.isEmpty && content.isEmpty) {
      unawaited(
        AppEasyLoading.showError('Please enter a headline or message.'),
      );
      return false;
    }
    if (isBusy.value) return false;

    final resolvedTitle = title.isEmpty ? 'Announcement' : title;
    final now = DateTime.now();

    if (!isUsingFirestore) {
      saveNote(id: existing?.id, title: resolvedTitle, content: content);
      unawaited(
        AppEasyLoading.showSuccess(
          existing == null ? 'Announcement posted.' : 'Announcement updated.',
        ),
      );
      return true;
    }

    final groupId = _boundGroupId!;
    isBusy.value = true;
    try {
      final notice = existing == null
          ? Note(
              id: _repository.generateNoticeId(groupId),
              groupId: groupId,
              title: resolvedTitle,
              content: content,
              authorId: currentUserId,
              authorName: currentUserName,
              authorRole: currentUserRole,
              isPinned: isManager ? pinOnSave.value : false,
              replies: const <NoticeReply>[],
              createdAt: now,
              updatedAt: now,
            )
          : existing.copyWith(
              groupId: groupId,
              title: resolvedTitle,
              content: content,
              isPinned: isManager ? pinOnSave.value : existing.isPinned,
              updatedAt: now,
            );

      await _repository.saveNotice(groupId: groupId, notice: notice);
      unawaited(
        AppEasyLoading.showSuccess(
          existing == null ? 'Announcement posted.' : 'Announcement updated.',
        ),
      );
      return true;
    } on AppAuthException catch (error) {
      unawaited(AppEasyLoading.showError(error.message));
      return false;
    } catch (_) {
      unawaited(
        AppEasyLoading.showError('Unable to save announcement right now.'),
      );
      return false;
    } finally {
      isBusy.value = false;
    }
  }

  Future<bool> submitReply(Note notice) async {
    final message = replyController.text.trim();
    if (message.isEmpty) {
      unawaited(AppEasyLoading.showError('Please write a reply first.'));
      return false;
    }
    if (isBusy.value) return false;

    final now = DateTime.now();
    final reply = NoticeReply(
      id: now.microsecondsSinceEpoch.toString(),
      authorId: currentUserId,
      authorName: currentUserName,
      authorRole: currentUserRole,
      message: message,
      createdAt: now,
    );

    if (!isUsingFirestore) {
      final index = notes.indexWhere((n) => n.id == notice.id);
      if (index != -1) {
        final updatedReplies = <NoticeReply>[...notes[index].replies, reply];
        notes[index] = notes[index].copyWith(
          replies: updatedReplies,
          updatedAt: now,
        );
        _persistLocal();
      }
      replyController.clear();
      unawaited(AppEasyLoading.showSuccess('Reply posted.'));
      return true;
    }

    isBusy.value = true;
    try {
      await _repository.addReply(
        groupId: _boundGroupId!,
        noticeId: notice.id,
        reply: reply,
      );
      replyController.clear();
      unawaited(AppEasyLoading.showSuccess('Reply posted.'));
      return true;
    } on AppAuthException catch (error) {
      unawaited(AppEasyLoading.showError(error.message));
      return false;
    } catch (_) {
      unawaited(AppEasyLoading.showError('Unable to post reply right now.'));
      return false;
    } finally {
      isBusy.value = false;
    }
  }

  Future<void> togglePin(Note notice) async {
    if (!isManager || isBusy.value) return;
    final nextPinned = !notice.isPinned;

    if (!isUsingFirestore) {
      final index = notes.indexWhere((n) => n.id == notice.id);
      if (index != -1) {
        notes[index] = notes[index].copyWith(
          isPinned: nextPinned,
          updatedAt: DateTime.now(),
        );
        _persistLocal();
      }
      return;
    }

    isBusy.value = true;
    try {
      await _repository.togglePin(
        groupId: _boundGroupId!,
        noticeId: notice.id,
        isPinned: nextPinned,
      );
      unawaited(
        AppEasyLoading.showSuccess(
          nextPinned ? 'Announcement pinned.' : 'Announcement unpinned.',
        ),
      );
    } on AppAuthException catch (error) {
      unawaited(AppEasyLoading.showError(error.message));
    } catch (_) {
      unawaited(AppEasyLoading.showError('Unable to update pin status.'));
    } finally {
      isBusy.value = false;
    }
  }

  Future<void> deleteAnnouncement(Note notice) async {
    if (!canEditOrDelete(notice) || isBusy.value) return;

    if (!isUsingFirestore) {
      deleteNote(notice.id);
      unawaited(AppEasyLoading.showSuccess('Announcement removed.'));
      return;
    }

    isBusy.value = true;
    try {
      await _repository.deleteNotice(
        groupId: _boundGroupId!,
        noticeId: notice.id,
      );
      unawaited(AppEasyLoading.showSuccess('Announcement removed.'));
    } on AppAuthException catch (error) {
      unawaited(AppEasyLoading.showError(error.message));
    } catch (_) {
      unawaited(
        AppEasyLoading.showError('Unable to delete announcement right now.'),
      );
    } finally {
      isBusy.value = false;
    }
  }

  void saveNote({String? id, required String title, required String content}) {
    final trimmedTitle = title.trim().isEmpty ? 'Announcement' : title.trim();
    final trimmedContent = content.trim();
    if (trimmedTitle.isEmpty && trimmedContent.isEmpty) return;

    final now = DateTime.now();
    final existingIndex = id == null
        ? -1
        : notes.indexWhere((note) => note.id == id);

    if (existingIndex == -1) {
      notes.add(
        Note(
          id: now.microsecondsSinceEpoch.toString(),
          title: trimmedTitle,
          content: trimmedContent,
          authorId: currentUserId,
          authorName: currentUserName,
          authorRole: currentUserRole,
          isPinned: isManager ? pinOnSave.value : false,
          createdAt: now,
          updatedAt: now,
        ),
      );
    } else {
      notes[existingIndex] = notes[existingIndex].copyWith(
        title: trimmedTitle,
        content: trimmedContent,
        isPinned: isManager ? pinOnSave.value : notes[existingIndex].isPinned,
        updatedAt: now,
      );
      notes.refresh();
    }

    _persistLocal();
  }

  void deleteNote(String id) {
    notes.removeWhere((note) => note.id == id);
    _persistLocal();
  }

  List<Note> _sortNotices(List<Note> items) {
    final sorted = List<Note>.from(items)
      ..sort((a, b) {
        if (a.isPinned != b.isPinned) {
          return a.isPinned ? -1 : 1;
        }
        return b.updatedAt.compareTo(a.updatedAt);
      });
    return sorted;
  }

  void _persistLocal() {
    final sorted = _sortNotices(notes.toList());
    notes.value = sorted;
    _repository.notes = sorted;
  }

  @override
  void onClose() {
    _subscription?.cancel();
    _groupWorker?.dispose();
    titleController.dispose();
    contentController.dispose();
    replyController.dispose();
    super.onClose();
  }
}
