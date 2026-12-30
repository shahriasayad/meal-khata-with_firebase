import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/theme/khata_colors.dart';
import '../../../core/utils/app_easy_loading.dart';
import '../../../core/widgets/khata_widgets.dart';
import '../../../data/models/note_model.dart';
import '../controller/notes_controller.dart';

class NotesScreen extends StatelessWidget {
  const NotesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = NotesController.instance;
    final gutter = KhataConstrainedBody.horizontalGutter(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Notes')),
      body: KhataConstrainedBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Obx(() {
                final notes = controller.notes;

                if (notes.isEmpty) {
                  return const KhataEmptyState(
                    icon: Icons.sticky_note_2_outlined,
                    title: 'No notes yet',
                    message:
                        'Keep bazaar reminders, kitchen checklists, or monthly notes here.',
                  );
                }

                return ListView.separated(
                  padding: EdgeInsets.fromLTRB(
                    gutter,
                    KhataSpace.sm,
                    gutter,
                    KhataSpace.xl,
                  ),
                  itemCount: notes.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: KhataSpace.md),
                  itemBuilder: (context, index) {
                    final note = notes[index];
                    return _NoteCard(
                      key: ValueKey(note.id),
                      note: note,
                      onTap: () => _showEditor(context, controller, note: note),
                      onDelete: () => _confirmDelete(context, controller, note),
                    );
                  },
                );
              }),
            ),
            KhataDockedActionBar(
              child: KhataButton.primary(
                label: 'Add Note',
                icon: Icons.add_rounded,
                onPressed: () => _showEditor(context, controller),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showEditor(
    BuildContext context,
    NotesController controller, {
    Note? note,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _NoteEditorSheet(controller: controller, note: note),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    NotesController controller,
    Note note,
  ) async {
    final confirmed = await showKhataConfirmDialog(
      context: context,
      title: 'Delete note?',
      message: 'This note will be removed from the device.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (confirmed) {
      controller.deleteNote(note.id);
      AppEasyLoading.showSuccess('Note removed.');
    }
  }
}

class _NoteCard extends StatelessWidget {
  final Note note;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _NoteCard({
    super.key,
    required this.note,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final textTheme = context.khataText;
    final preview = note.content.trim().isEmpty
        ? 'No content'
        : note.content.trim().replaceAll('\n', ' ');

    return KhataCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(
        KhataSpace.lg,
        KhataSpace.md,
        KhataSpace.xs,
        KhataSpace.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  note.title,
                  style: textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              KhataIconButton(
                icon: Icons.delete_outline,
                tooltip: 'Delete note',
                iconSize: 20,
                color: khata.destructiveInk,
                onPressed: onDelete,
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: KhataSpace.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  preview,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: khata.mutedForeground,
                  ),
                ),
                const SizedBox(height: KhataSpace.sm),
                Text(
                  'Updated ${DateFormat('dd MMM yyyy · hh:mm a').format(note.updatedAt)}',
                  style: textTheme.labelSmall?.copyWith(
                    color: khata.mutedForeground,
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

class _NoteEditorSheet extends StatefulWidget {
  final NotesController controller;
  final Note? note;

  const _NoteEditorSheet({required this.controller, this.note});

  @override
  State<_NoteEditorSheet> createState() => _NoteEditorSheetState();
}

class _NoteEditorSheetState extends State<_NoteEditorSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note?.title ?? '');
    _contentController = TextEditingController(
      text: widget.note?.content ?? '',
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.note == null;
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
              title: isNew ? 'New Note' : 'Edit Note',
              subtitle: 'Saved locally on this device.',
            ),
            const SizedBox(height: KhataSpace.lg),
            TextField(
              controller: _titleController,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: KhataSpace.md),
            TextField(
              controller: _contentController,
              minLines: 4,
              maxLines: 8,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Note',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: KhataSpace.lg),
            KhataButton.primary(
              label: 'Save',
              icon: Icons.save_outlined,
              onPressed: () {
                if (_titleController.text.trim().isEmpty &&
                    _contentController.text.trim().isEmpty) {
                  AppEasyLoading.showError(
                    'Please enter a title or note content.',
                  );
                  return;
                }
                widget.controller.saveNote(
                  id: widget.note?.id,
                  title: _titleController.text,
                  content: _contentController.text,
                );
                Navigator.pop(context);
                AppEasyLoading.showSuccess(
                  isNew
                      ? 'Note added successfully.'
                      : 'Note updated successfully.',
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
