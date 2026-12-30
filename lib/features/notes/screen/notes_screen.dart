import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/theme/khata_colors.dart';
import '../../../core/utils/app_easy_loading.dart';
import '../../../core/widgets/khata_widgets.dart';
import '../../../data/models/note_model.dart';
import '../controller/notes_controller.dart';

/// 2-column editorial pinboard grid for bazaar lists and kitchen reminders.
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

                return LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = constraints.maxWidth >= 560 ? 3 : 2;
                    return GridView.builder(
                      padding: EdgeInsets.fromLTRB(
                        gutter,
                        KhataSpace.sm,
                        gutter,
                        KhataSpace.xl,
                      ),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        mainAxisSpacing: KhataSpace.md,
                        crossAxisSpacing: KhataSpace.md,
                        childAspectRatio: 0.92,
                      ),
                      itemCount: notes.length,
                      itemBuilder: (context, index) {
                        final note = notes[index];
                        return _PinboardNoteTile(
                          key: ValueKey(note.id),
                          note: note,
                          accentIndex: index,
                          onTap: () =>
                              _showEditor(context, controller, note: note),
                          onDelete: () =>
                              _confirmDelete(context, controller, note),
                        );
                      },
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

class _PinboardNoteTile extends StatelessWidget {
  final Note note;
  final int accentIndex;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _PinboardNoteTile({
    super.key,
    required this.note,
    required this.accentIndex,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final textTheme = context.khataText;
    final preview = note.content.trim().isEmpty
        ? 'No content'
        : note.content.trim();

    final accentColors = [khata.meal, khata.expense, khata.advance];
    final accent = accentColors[accentIndex % accentColors.length];

    return KhataCard(
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(height: 4, color: accent),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                KhataSpace.md,
                KhataSpace.sm,
                KhataSpace.xs,
                KhataSpace.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            note.title,
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      KhataIconButton(
                        icon: Icons.delete_outline,
                        tooltip: 'Delete note',
                        iconSize: 18,
                        color: khata.destructiveInk,
                        onPressed: onDelete,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: KhataSpace.sm),
                      child: Text(
                        preview,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: khata.mutedForeground,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: KhataSpace.xs),
                  Text(
                    DateFormat('dd MMM · hh:mm a').format(note.updatedAt),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelSmall?.copyWith(
                      color: khata.mutedForeground,
                      letterSpacing: 0,
                    ),
                  ),
                ],
              ),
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
