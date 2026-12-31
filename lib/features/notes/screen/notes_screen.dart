import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/localization/khata_formatters.dart';
import '../../../core/localization/l10n_extensions.dart';
import '../../../core/theme/khata_colors.dart';
import '../../../core/widgets/khata_widgets.dart';
import '../../../data/models/note_model.dart';
import '../controller/notes_controller.dart';

/// Shared mess Notice & Announcement Board where members post updates and reply.
class NotesScreen extends StatelessWidget {
  const NotesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = NotesController.instance;
    final gutter = KhataConstrainedBody.horizontalGutter(context);
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.noticeBoardTitle),
        actions: [
          KhataIconButton(
            icon: Icons.refresh_rounded,
            tooltip: l10n.refreshAnnouncementsTooltip,
            color: context.khata.foreground,
            onPressed: () => controller.loadNotices(refresh: true),
          ),
        ],
      ),
      body: KhataConstrainedBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Obx(
              () => Padding(
                padding: EdgeInsets.symmetric(horizontal: gutter),
                child: KhataSyncBanner(
                  isLoading:
                      controller.isLoading.value && controller.notes.isNotEmpty,
                  errorMessage: controller.errorMessage.value,
                  onRetry: () => controller.loadNotices(refresh: true),
                  margin: const EdgeInsets.only(top: KhataSpace.sm),
                ),
              ),
            ),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value && controller.notes.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                final notices = controller.notes;
                final hasMore = controller.hasMore.value;
                final isLoadingMore = controller.isLoadingMore.value;

                if (notices.isEmpty) {
                  return RefreshIndicator(
                    color: context.khata.primaryInk,
                    onRefresh: () => controller.loadNotices(refresh: true),
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        const SizedBox(height: 64),
                        KhataEmptyState(
                          icon: Icons.campaign_outlined,
                          title: l10n.noAnnouncementsYetTitle,
                          message: l10n.noAnnouncementsYetMessage,
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  color: context.khata.primaryInk,
                  onRefresh: () => controller.loadNotices(refresh: true),
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      gutter,
                      KhataSpace.sm,
                      gutter,
                      KhataSpace.xl,
                    ),
                    itemCount: notices.length + (hasMore ? 1 : 0),
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: KhataSpace.md),
                    itemBuilder: (context, index) {
                      if (index >= notices.length) {
                        return KhataButton.secondary(
                          label: l10n.loadOlderAnnouncements,
                          icon: Icons.expand_more_rounded,
                          fullWidth: true,
                          isLoading: isLoadingMore,
                          onPressed: isLoadingMore
                              ? null
                              : controller.loadMoreNotices,
                        );
                      }
                      final notice = notices[index];
                      return _NoticeCard(
                        key: ValueKey(notice.id),
                        notice: notice,
                        canPin: controller.isManager,
                        canManage: controller.canEditOrDelete(notice),
                        onReply: () =>
                            _showReplySheet(context, controller, notice),
                        onTogglePin: () => controller.togglePin(notice),
                        onEdit: () => _showComposer(
                          context,
                          controller,
                          existing: notice,
                        ),
                        onDelete: () =>
                            _confirmDelete(context, controller, notice),
                      );
                    },
                  ),
                );
              }),
            ),
            KhataDockedActionBar(
              child: KhataButton.primary(
                label: l10n.postAnnouncement,
                icon: Icons.campaign_outlined,
                onPressed: () => _showComposer(context, controller),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showComposer(
    BuildContext context,
    NotesController controller, {
    Note? existing,
  }) async {
    controller.prepareEditor(existing);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) =>
          _AnnouncementComposerSheet(controller: controller, existing: existing),
    );
  }

  Future<void> _showReplySheet(
    BuildContext context,
    NotesController controller,
    Note notice,
  ) async {
    controller.prepareReply();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _ReplySheet(controller: controller, notice: notice),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    NotesController controller,
    Note notice,
  ) async {
    final l10n = context.l10n;
    final confirmed = await showKhataConfirmDialog(
      context: context,
      title: l10n.deleteAnnouncementTitle,
      message: l10n.deleteAnnouncementMessage,
      confirmLabel: l10n.delete,
      isDestructive: true,
    );
    if (confirmed) {
      await controller.deleteAnnouncement(notice);
    }
  }
}

class _NoticeCard extends StatelessWidget {
  final Note notice;
  final bool canPin;
  final bool canManage;
  final VoidCallback onReply;
  final VoidCallback onTogglePin;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _NoticeCard({
    super.key,
    required this.notice,
    required this.canPin,
    required this.canManage,
    required this.onReply,
    required this.onTogglePin,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final textTheme = context.khataText;
    final l10n = context.l10n;
    final locale = context.khataLocale;
    final author = notice.authorName.trim().isNotEmpty
        ? notice.authorName.trim()
        : l10n.messMember;
    final isAuthorManager = notice.authorRole == 'manager';
    final timeText = KhataFormatters.formatShortDateTime(
      notice.updatedAt,
      locale,
    );

    return KhataCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (notice.isPinned) Container(height: 3, color: khata.meal),
          Padding(
            padding: const EdgeInsets.all(KhataSpace.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: KhataSpace.xs,
                        runSpacing: KhataSpace.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            author,
                            style: textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          KhataBadge(
                            label: isAuthorManager
                                ? l10n.roleManager
                                : l10n.roleMember,
                            tone: isAuthorManager
                                ? KhataBadgeTone.advance
                                : KhataBadgeTone.neutral,
                          ),
                          if (notice.isPinned)
                            KhataBadge(
                              label: l10n.pinned,
                              tone: KhataBadgeTone.meal,
                            ),
                        ],
                      ),
                    ),
                    if (canPin || canManage)
                      PopupMenuButton<String>(
                        icon: Icon(
                          Icons.more_horiz,
                          color: khata.mutedForeground,
                        ),
                        onSelected: (value) {
                          if (value == 'pin') onTogglePin();
                          if (value == 'edit') onEdit();
                          if (value == 'delete') onDelete();
                        },
                        itemBuilder: (_) => [
                          if (canPin)
                            PopupMenuItem<String>(
                              value: 'pin',
                              child: Text(
                                notice.isPinned
                                    ? l10n.unpinAnnouncement
                                    : l10n.pinAnnouncement,
                              ),
                            ),
                          if (canManage)
                            PopupMenuItem<String>(
                              value: 'edit',
                              child: Text(l10n.edit),
                            ),
                          if (canManage)
                            PopupMenuItem<String>(
                              value: 'delete',
                              child: Text(
                                l10n.delete,
                                style: TextStyle(color: khata.destructiveInk),
                              ),
                            ),
                        ],
                      ),
                  ],
                ),
                Text(
                  timeText,
                  style: textTheme.labelSmall?.copyWith(
                    color: khata.mutedForeground,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: KhataSpace.sm),
                Text(
                  notice.title,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (notice.content.trim().isNotEmpty) ...[
                  const SizedBox(height: KhataSpace.xs),
                  Text(
                    notice.content.trim(),
                    style: textTheme.bodyMedium?.copyWith(
                      color: khata.foreground,
                    ),
                  ),
                ],
                if (notice.replies.isNotEmpty) ...[
                  const SizedBox(height: KhataSpace.md),
                  Container(
                    padding: const EdgeInsets.all(KhataSpace.sm),
                    decoration: BoxDecoration(
                      color: khata.muted,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: khata.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (int i = 0; i < notice.replies.length; i++) ...[
                          if (i > 0)
                            Divider(height: KhataSpace.md, color: khata.border),
                          _ReplyTile(reply: notice.replies[i]),
                        ],
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: KhataSpace.sm),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: onReply,
                    icon: const Icon(Icons.reply_rounded, size: 18),
                    label: Text(
                      notice.replies.isEmpty
                          ? l10n.reply
                          : l10n.replyWithCount(
                              KhataFormatters.formatInt(
                                notice.replies.length,
                                locale,
                              ),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReplyTile extends StatelessWidget {
  final NoticeReply reply;

  const _ReplyTile({required this.reply});

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final textTheme = context.khataText;
    final timeText = KhataFormatters.formatShortDateTime(
      reply.createdAt,
      context.khataLocale,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                reply.authorName,
                style: textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              timeText,
              style: textTheme.labelSmall?.copyWith(
                color: khata.mutedForeground,
                letterSpacing: 0,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(reply.message, style: textTheme.bodySmall),
      ],
    );
  }
}

class _AnnouncementComposerSheet extends StatelessWidget {
  final NotesController controller;
  final Note? existing;

  const _AnnouncementComposerSheet({required this.controller, this.existing});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isNew = existing == null;
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 4,
          bottom: MediaQuery.viewInsetsOf(context).bottom + KhataSpace.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            KhataSheetHeader(
              title: isNew ? l10n.postAnnouncement : l10n.editAnnouncement,
              subtitle: l10n.announcementSheetSubtitle,
            ),
            const SizedBox(height: KhataSpace.lg),
            TextField(
              controller: controller.titleController,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.headlineLabel,
                hintText: l10n.headlineHint,
              ),
            ),
            const SizedBox(height: KhataSpace.md),
            TextField(
              controller: controller.contentController,
              minLines: 4,
              maxLines: 8,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.announcementDetailsLabel,
                alignLabelWithHint: true,
              ),
            ),
            if (controller.isManager) ...[
              const SizedBox(height: KhataSpace.sm),
              Obx(
                () => SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.pinToTopOfBoard),
                  value: controller.pinOnSave.value,
                  onChanged: controller.setPinOnSave,
                ),
              ),
            ],
            const SizedBox(height: KhataSpace.lg),
            Obx(
              () => KhataButton.primary(
                label: isNew ? l10n.postAnnouncement : l10n.saveChanges,
                icon: Icons.send_rounded,
                isLoading: controller.isBusy.value,
                onPressed: () async {
                  final saved = await controller.saveAnnouncement(
                    existing: existing,
                  );
                  if (saved && context.mounted) {
                    Navigator.pop(context);
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReplySheet extends StatelessWidget {
  final NotesController controller;
  final Note notice;

  const _ReplySheet({required this.controller, required this.notice});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 4,
          bottom: MediaQuery.viewInsetsOf(context).bottom + KhataSpace.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            KhataSheetHeader(
              title: l10n.replyToAnnouncementTitle,
              subtitle: notice.title,
            ),
            const SizedBox(height: KhataSpace.lg),
            TextField(
              controller: controller.replyController,
              minLines: 2,
              maxLines: 5,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.yourReplyLabel,
                hintText: l10n.yourReplyHint,
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: KhataSpace.lg),
            Obx(
              () => KhataButton.primary(
                label: l10n.sendReply,
                icon: Icons.reply_rounded,
                isLoading: controller.isBusy.value,
                onPressed: () async {
                  final sent = await controller.submitReply(notice);
                  if (sent && context.mounted) {
                    Navigator.pop(context);
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
