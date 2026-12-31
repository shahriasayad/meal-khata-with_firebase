import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/localization/locale_controller.dart';
import '../../../core/utils/app_easy_loading.dart';
import '../../../data/models/note_model.dart';
import '../../../data/remote/firebase/firebase_auth_error_mapper.dart';
import '../../../data/repositories/notes_repository.dart';
import '../../auth/view_models/auth_view_model.dart';

class NotesController extends GetxController {
  NotesController({NotesRepository? repository})
    : _repository = repository ?? NotesRepository();

  static const int pageSize = 20;

  final NotesRepository _repository;
  final notes = <Note>[].obs;
  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final hasMore = false.obs;
  final errorMessage = RxnString();
  final isBusy = false.obs;

  final titleController = TextEditingController();
  final contentController = TextEditingController();
  final replyController = TextEditingController();
  final pinOnSave = false.obs;

  Worker? _groupWorker;
  String? _boundGroupId;
  Object? _lastCursor;
  int _loadToken = 0;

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
  String get currentUserName =>
      _authVm?.displayName ?? LocaleController.currentL10n.roleMember;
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
    _attachGroupWatcher();
  }

  void _attachGroupWatcher() {
    final authVm = _authVm;
    if (authVm == null || !_repository.isFirestoreAvailable) {
      reload();
      return;
    }
    _bindToGroup(authVm.activeGroup.value?.id);
    _groupWorker = ever(authVm.activeGroup, (group) {
      _bindToGroup(group?.id);
    });
  }

  void resetSessionState() {
    _loadToken++;
    _boundGroupId = null;
    _lastCursor = null;
    notes.clear();
    isLoading.value = false;
    isLoadingMore.value = false;
    hasMore.value = false;
    errorMessage.value = null;
    titleController.clear();
    contentController.clear();
    replyController.clear();
    pinOnSave.value = false;
  }

  void _bindToGroup(String? groupId) {
    final normalized = groupId?.trim();
    if (normalized == null ||
        normalized.isEmpty ||
        !_repository.isFirestoreAvailable) {
      final wasBound = _boundGroupId != null;
      _boundGroupId = null;
      _lastCursor = null;
      hasMore.value = false;
      isLoading.value = false;
      isLoadingMore.value = false;
      errorMessage.value = null;
      if (wasBound) {
        // Clear cloud notices on sign-out/group-clear without leaking local Hive notes.
        notes.clear();
      } else {
        reload();
      }
      return;
    }

    if (_boundGroupId == normalized && notes.isNotEmpty) {
      return;
    }

    _boundGroupId = normalized;
    _lastCursor = null;
    hasMore.value = false;
    notes.clear();
    unawaited(loadNotices(refresh: true));
  }

  Future<void> loadNotices({bool refresh = false}) async {
    final groupId = _boundGroupId;
    if (groupId == null || !_repository.isFirestoreAvailable) {
      reload();
      return;
    }
    if (!refresh && isLoading.value) return;

    final token = ++_loadToken;
    isLoading.value = true;
    errorMessage.value = null;
    _lastCursor = null;

    try {
      final page = await _repository.fetchGroupNoticesPage(
        groupId: groupId,
        limit: pageSize,
      );
      if (token != _loadToken || _boundGroupId != groupId) return;
      notes.assignAll(_sortNotices(page.items));
      _lastCursor = page.lastCursor;
      hasMore.value = page.hasMore;
    } on AppAuthException catch (error) {
      if (token != _loadToken || _boundGroupId != groupId) return;
      errorMessage.value = KhataL10nMapper.errorMessage(
        error,
        LocaleController.currentL10n,
      );
    } catch (_) {
      if (token != _loadToken || _boundGroupId != groupId) return;
      errorMessage.value =
          LocaleController.currentL10n.unableToLoadAnnouncements;
    } finally {
      if (token == _loadToken) {
        isLoading.value = false;
      }
    }
  }

  Future<void> loadMoreNotices() async {
    final groupId = _boundGroupId;
    if (groupId == null ||
        !_repository.isFirestoreAvailable ||
        !hasMore.value ||
        isLoadingMore.value ||
        isLoading.value) {
      return;
    }

    final token = _loadToken;
    isLoadingMore.value = true;
    try {
      final page = await _repository.fetchGroupNoticesPage(
        groupId: groupId,
        limit: pageSize,
        startAfterCursor: _lastCursor,
      );
      if (token != _loadToken || _boundGroupId != groupId) return;
      final existingIds = notes.map((n) => n.id).toSet();
      final combined = <Note>[
        ...notes,
        ...page.items.where((n) => !existingIds.contains(n.id)),
      ];
      notes.assignAll(_sortNotices(combined));
      _lastCursor = page.lastCursor;
      hasMore.value = page.hasMore;
    } catch (_) {
      unawaited(
        AppEasyLoading.showError(
          LocaleController.currentL10n.unableToLoadOlderAnnouncements,
        ),
      );
    } finally {
      isLoadingMore.value = false;
    }
  }

  void reload() {
    if (isUsingFirestore) {
      unawaited(loadNotices(refresh: true));
      return;
    }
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
    final l10n = LocaleController.currentL10n;
    final title = titleController.text.trim();
    final content = contentController.text.trim();
    if (title.isEmpty && content.isEmpty) {
      unawaited(
        AppEasyLoading.showError(l10n.validationEnterHeadlineOrMessage),
      );
      return false;
    }
    if (isBusy.value) return false;

    final resolvedTitle = title.isEmpty ? l10n.defaultAnnouncementTitle : title;
    final now = DateTime.now();

    if (!isUsingFirestore) {
      saveNote(id: existing?.id, title: resolvedTitle, content: content);
      unawaited(
        AppEasyLoading.showSuccess(
          existing == null ? l10n.announcementPosted : l10n.announcementUpdated,
        ),
      );
      return true;
    }

    final groupId = _boundGroupId!;
    isBusy.value = true;
    try {
      if (existing == null) {
        final notice = Note(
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
        );
        await _repository.saveNotice(groupId: groupId, notice: notice);
        notes.assignAll(_sortNotices(<Note>[notice, ...notes]));
        unawaited(AppEasyLoading.showSuccess(l10n.announcementPosted));
      } else {
        final updated = existing.copyWith(
          groupId: groupId,
          title: resolvedTitle,
          content: content,
          isPinned: isManager ? pinOnSave.value : existing.isPinned,
          updatedAt: now,
        );
        // Partial update preserves concurrent replies from other group members.
        await _repository.updateNotice(
          groupId: groupId,
          notice: updated,
          previous: existing,
        );
        final nextList = notes
            .map((n) => n.id == existing.id ? updated : n)
            .toList();
        notes.assignAll(_sortNotices(nextList));
        unawaited(AppEasyLoading.showSuccess(l10n.announcementUpdated));
      }
      return true;
    } on AppAuthException catch (error) {
      unawaited(
        AppEasyLoading.showError(KhataL10nMapper.errorMessage(error, l10n)),
      );
      return false;
    } catch (_) {
      unawaited(AppEasyLoading.showError(l10n.unableToSaveAnnouncement));
      return false;
    } finally {
      isBusy.value = false;
    }
  }

  Future<bool> submitReply(Note notice) async {
    final l10n = LocaleController.currentL10n;
    final message = replyController.text.trim();
    if (message.isEmpty) {
      unawaited(AppEasyLoading.showError(l10n.validationWriteReplyFirst));
      return false;
    }
    if (isBusy.value) return false;

    final now = DateTime.now();
    final reply = NoticeReply(
      id: '${now.microsecondsSinceEpoch}_$currentUserId',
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
      unawaited(AppEasyLoading.showSuccess(l10n.replyPosted));
      return true;
    }

    isBusy.value = true;
    try {
      await _repository.addReply(
        groupId: _boundGroupId!,
        noticeId: notice.id,
        reply: reply,
      );
      final nextList = notes.map((n) {
        if (n.id != notice.id) return n;
        return n.copyWith(
          replies: <NoticeReply>[...n.replies, reply],
          updatedAt: now,
        );
      }).toList();
      notes.assignAll(_sortNotices(nextList));
      replyController.clear();
      unawaited(AppEasyLoading.showSuccess(l10n.replyPosted));
      return true;
    } on AppAuthException catch (error) {
      unawaited(
        AppEasyLoading.showError(KhataL10nMapper.errorMessage(error, l10n)),
      );
      return false;
    } catch (_) {
      unawaited(AppEasyLoading.showError(l10n.unableToPostReply));
      return false;
    } finally {
      isBusy.value = false;
    }
  }

  Future<void> togglePin(Note notice) async {
    if (!isManager || isBusy.value) return;
    final l10n = LocaleController.currentL10n;
    final nextPinned = !notice.isPinned;
    final now = DateTime.now();

    if (!isUsingFirestore) {
      final index = notes.indexWhere((n) => n.id == notice.id);
      if (index != -1) {
        notes[index] = notes[index].copyWith(
          isPinned: nextPinned,
          updatedAt: now,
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
      final nextList = notes
          .map(
            (n) => n.id == notice.id
                ? n.copyWith(isPinned: nextPinned, updatedAt: now)
                : n,
          )
          .toList();
      notes.assignAll(_sortNotices(nextList));
      unawaited(
        AppEasyLoading.showSuccess(
          nextPinned ? l10n.announcementPinned : l10n.announcementUnpinned,
        ),
      );
    } on AppAuthException catch (error) {
      unawaited(
        AppEasyLoading.showError(KhataL10nMapper.errorMessage(error, l10n)),
      );
    } catch (_) {
      unawaited(AppEasyLoading.showError(l10n.unableToUpdatePinStatus));
    } finally {
      isBusy.value = false;
    }
  }

  Future<void> deleteAnnouncement(Note notice) async {
    if (!canEditOrDelete(notice) || isBusy.value) return;
    final l10n = LocaleController.currentL10n;

    if (!isUsingFirestore) {
      deleteNote(notice.id);
      unawaited(AppEasyLoading.showSuccess(l10n.announcementRemoved));
      return;
    }

    isBusy.value = true;
    try {
      await _repository.deleteNotice(
        groupId: _boundGroupId!,
        noticeId: notice.id,
      );
      notes.removeWhere((n) => n.id == notice.id);
      unawaited(AppEasyLoading.showSuccess(l10n.announcementRemoved));
    } on AppAuthException catch (error) {
      unawaited(
        AppEasyLoading.showError(KhataL10nMapper.errorMessage(error, l10n)),
      );
    } catch (_) {
      unawaited(AppEasyLoading.showError(l10n.unableToDeleteAnnouncement));
    } finally {
      isBusy.value = false;
    }
  }

  void saveNote({String? id, required String title, required String content}) {
    final trimmedTitle = title.trim().isEmpty
        ? LocaleController.currentL10n.defaultAnnouncementTitle
        : title.trim();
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
    _groupWorker?.dispose();
    titleController.dispose();
    contentController.dispose();
    replyController.dispose();
    super.onClose();
  }
}
