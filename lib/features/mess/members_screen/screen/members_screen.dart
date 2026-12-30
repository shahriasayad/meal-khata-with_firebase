import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/khata_colors.dart';
import '../../../../core/utils/app_easy_loading.dart';
import '../../../../core/widgets/khata_widgets.dart';
import '../../../../data/models/mess_models.dart';
import '../controller/members_screen_controller.dart';

class MembersScreen extends StatelessWidget {
  const MembersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = MembersScreenController.instance;
    final gutter = KhataConstrainedBody.horizontalGutter(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Members'),
        actions: [
          Obx(() {
            if (!controller.canOpenInvitations) return const SizedBox.shrink();
            return KhataIconButton(
              icon: Icons.vpn_key_outlined,
              tooltip: 'Invitations & Approvals',
              color: context.khata.primaryInk,
              onPressed: controller.openInvitations,
            );
          }),
        ],
      ),
      body: KhataConstrainedBody(
        child: Obx(() {
          final canManage = controller.canManageMembers;
          final memberList = controller.members;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: memberList.isEmpty
                    ? const KhataEmptyState(
                        icon: Icons.people_outline,
                        title: 'No members yet',
                        message:
                            'Add your mess members to track daily meals and balances.',
                      )
                    : canManage
                    ? ReorderableListView.builder(
                        padding: EdgeInsets.fromLTRB(
                          gutter,
                          KhataSpace.sm,
                          gutter,
                          KhataSpace.xl,
                        ),
                        buildDefaultDragHandles: false,
                        itemCount: memberList.length,
                        itemBuilder: (_, int index) => Padding(
                          key: ValueKey(memberList[index].id),
                          padding: const EdgeInsets.only(bottom: KhataSpace.sm),
                          child: _MemberListCard(
                            member: memberList[index],
                            index: index,
                            canManage: true,
                            onEdit: () => _showMemberDialog(
                              context,
                              controller,
                              existing: memberList[index],
                            ),
                            onDelete: () => _confirmDelete(
                              context,
                              controller,
                              memberList[index],
                            ),
                          ),
                        ),
                        onReorderItem: controller.reorderMembers,
                      )
                    : ListView.separated(
                        padding: EdgeInsets.fromLTRB(
                          gutter,
                          KhataSpace.sm,
                          gutter,
                          KhataSpace.xl,
                        ),
                        itemCount: memberList.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: KhataSpace.sm),
                        itemBuilder: (_, int index) => _MemberListCard(
                          key: ValueKey(memberList[index].id),
                          member: memberList[index],
                          index: index,
                          canManage: false,
                        ),
                      ),
              ),
              if (canManage)
                KhataDockedActionBar(
                  child: KhataButton.primary(
                    label: 'Add Member',
                    icon: Icons.person_add_outlined,
                    onPressed: () => _showMemberDialog(context, controller),
                  ),
                ),
            ],
          );
        }),
      ),
    );
  }

  Future<void> _showMemberDialog(
    BuildContext context,
    MembersScreenController controller, {
    Member? existing,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (_) =>
          _MemberFormDialog(controller: controller, existing: existing),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    MembersScreenController controller,
    Member member,
  ) async {
    final confirmed = await showKhataConfirmDialog(
      context: context,
      title: 'Delete Member?',
      message:
          'Remove "${member.name}"? All meal and payment records for this member will also be removed.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (confirmed) {
      controller.deleteMember(member.id);
    }
  }
}

class _MemberListCard extends StatelessWidget {
  final Member member;
  final int index;
  final bool canManage;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const _MemberListCard({
    super.key,
    required this.member,
    required this.index,
    required this.canManage,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final textTheme = context.khataText;

    return KhataCard(
      padding: const EdgeInsets.symmetric(
        horizontal: KhataSpace.md,
        vertical: KhataSpace.sm,
      ),
      child: Row(
        children: [
          if (canManage) ...[
            ReorderableDragStartListener(
              index: index,
              child: Padding(
                padding: const EdgeInsets.only(right: KhataSpace.sm),
                child: Icon(
                  Icons.drag_indicator_rounded,
                  size: 20,
                  color: khata.mutedForeground,
                ),
              ),
            ),
          ],
          KhataAvatar(name: member.name, radius: 19),
          const SizedBox(width: KhataSpace.md),
          Expanded(
            child: Text(
              member.name,
              style: textTheme.titleMedium,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (canManage) ...[
            KhataIconButton(
              icon: Icons.edit_outlined,
              tooltip: 'Edit ${member.name}',
              iconSize: 20,
              onPressed: onEdit,
            ),
            KhataIconButton(
              icon: Icons.delete_outline,
              tooltip: 'Delete ${member.name}',
              iconSize: 20,
              color: khata.destructiveInk,
              onPressed: onDelete,
            ),
          ],
        ],
      ),
    );
  }
}

class _MemberFormDialog extends StatefulWidget {
  final MembersScreenController controller;
  final Member? existing;

  const _MemberFormDialog({required this.controller, this.existing});

  @override
  State<_MemberFormDialog> createState() => _MemberFormDialogState();
}

class _MemberFormDialogState extends State<_MemberFormDialog> {
  late final TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: widget.existing?.name ?? '');
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    return AlertDialog(
      title: Text(isEdit ? 'Edit Member' : 'Add Member'),
      content: TextField(
        controller: _textController,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(
          labelText: 'Name',
          hintText: 'Member full name',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        KhataButton(
          label: isEdit ? 'Save' : 'Add',
          onPressed: () {
            final trimmed = _textController.text.trim();
            if (trimmed.isEmpty) {
              AppEasyLoading.showError('Please enter a member name.');
              return;
            }
            Navigator.pop(context);
            if (isEdit) {
              widget.controller.updateMember(widget.existing!.id, trimmed);
              AppEasyLoading.showSuccess('Member updated.');
            } else {
              widget.controller.addMember(trimmed);
              AppEasyLoading.showSuccess('Member added.');
            }
          },
        ),
      ],
    );
  }
}
