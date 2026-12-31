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
    final khata = context.khata;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Members'),
        actions: [
          Obx(() {
            if (!controller.canOpenInvitations) return const SizedBox.shrink();
            return KhataIconButton(
              icon: Icons.vpn_key_outlined,
              tooltip: 'Invitations & Approvals',
              color: khata.primaryInk,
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
              if (memberList.isNotEmpty)
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    gutter,
                    KhataSpace.sm,
                    gutter,
                    KhataSpace.sm,
                  ),
                  child: Row(
                    children: [
                      KhataBadge(
                        label: '${memberList.length} active',
                        tone: KhataBadgeTone.primary,
                      ),
                      if (canManage) ...[
                        const SizedBox(width: KhataSpace.sm),
                        Expanded(
                          child: Text(
                            'Drag handle to set roster order',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.khataText.bodySmall?.copyWith(
                              color: khata.mutedForeground,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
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
                          KhataSpace.xs,
                          gutter,
                          KhataSpace.xl,
                        ),
                        buildDefaultDragHandles: false,
                        itemCount: memberList.length,
                        itemBuilder: (_, int index) {
                          final member = memberList[index];
                          return Container(
                            key: ValueKey(member.id),
                            decoration: BoxDecoration(
                              color: khata.card,
                              border: Border(
                                top: index == 0
                                    ? BorderSide(color: khata.border)
                                    : BorderSide.none,
                                left: BorderSide(color: khata.border),
                                right: BorderSide(color: khata.border),
                                bottom: BorderSide(color: khata.border),
                              ),
                              borderRadius: BorderRadius.vertical(
                                top: index == 0
                                    ? const Radius.circular(KhataRadius.card)
                                    : Radius.zero,
                                bottom: index == memberList.length - 1
                                    ? const Radius.circular(KhataRadius.card)
                                    : Radius.zero,
                              ),
                            ),
                            child: _MemberRosterRow(
                              member: member,
                              index: index,
                              canManage: true,
                              isManager: controller.isMemberManager(member.id),
                              isYou: controller.isCurrentUser(member.id),
                              canDelete: controller.canDeleteMember(member.id),
                              onEdit: () => _showMemberDialog(
                                context,
                                controller,
                                existing: member,
                              ),
                              onDelete: () =>
                                  _confirmDelete(context, controller, member),
                            ),
                          );
                        },
                        onReorderItem: controller.reorderMembers,
                      )
                    : ListView(
                        padding: EdgeInsets.fromLTRB(
                          gutter,
                          KhataSpace.xs,
                          gutter,
                          KhataSpace.xl,
                        ),
                        children: [
                          KhataLedgerSheet(
                            dividerIndent: 64,
                            children: [
                              for (int i = 0; i < memberList.length; i++)
                                _MemberRosterRow(
                                  key: ValueKey(memberList[i].id),
                                  member: memberList[i],
                                  index: i,
                                  canManage: false,
                                  isManager: controller.isMemberManager(
                                    memberList[i].id,
                                  ),
                                  isYou: controller.isCurrentUser(
                                    memberList[i].id,
                                  ),
                                  canDelete: false,
                                ),
                            ],
                          ),
                        ],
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
    controller.prepareMemberInput(existing);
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
    final message = controller.isUsingFirestoreMembers
        ? 'Remove "${member.name}" from the active roster? Past meal, deposit, and expense records will remain preserved for historical accuracy.'
        : 'Remove "${member.name}"? All meal and payment records for this member will also be removed.';
    final confirmed = await showKhataConfirmDialog(
      context: context,
      title: 'Delete Member?',
      message: message,
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (confirmed) {
      await controller.deleteMemberAsync(member.id);
    }
  }
}

class _MemberRosterRow extends StatelessWidget {
  final Member member;
  final int index;
  final bool canManage;
  final bool isManager;
  final bool isYou;
  final bool canDelete;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const _MemberRosterRow({
    super.key,
    required this.member,
    required this.index,
    required this.canManage,
    required this.isManager,
    required this.isYou,
    required this.canDelete,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final textTheme = context.khataText;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: KhataSpace.md,
        vertical: KhataSpace.sm,
      ),
      child: Row(
        children: [
          if (canManage)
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
          SizedBox(
            width: 22,
            child: Text(
              '${index + 1}',
              style: context.khataAmountStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: khata.mutedForeground,
              ),
            ),
          ),
          KhataAvatar(name: member.name, radius: 18),
          const SizedBox(width: KhataSpace.md),
          Expanded(
            child: Wrap(
              spacing: KhataSpace.xs,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  member.name,
                  style: textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (isManager)
                  const KhataBadge(
                    label: 'Manager',
                    tone: KhataBadgeTone.advance,
                  ),
                if (isYou)
                  const KhataBadge(
                    label: 'You',
                    tone: KhataBadgeTone.neutral,
                  ),
              ],
            ),
          ),
          if (canManage) ...[
            KhataIconButton(
              icon: Icons.edit_outlined,
              tooltip: 'Edit ${member.name}',
              iconSize: 20,
              onPressed: onEdit,
            ),
            if (canDelete)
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

class _MemberFormDialog extends StatelessWidget {
  final MembersScreenController controller;
  final Member? existing;

  const _MemberFormDialog({required this.controller, this.existing});

  @override
  Widget build(BuildContext context) {
    final isEdit = existing != null;
    return AlertDialog(
      title: Text(isEdit ? 'Edit Member' : 'Add Member'),
      content: TextField(
        controller: controller.nameInputController,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(
          labelText: 'Name',
          hintText: 'Member full name',
        ),
      ),
      actions: [
        Obx(
          () => TextButton(
            onPressed: controller.isBusy.value
                ? null
                : () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ),
        Obx(
          () => KhataButton(
            label: isEdit ? 'Save' : 'Add',
            isLoading: controller.isBusy.value,
            onPressed: controller.isBusy.value
                ? null
                : () async {
                    final trimmed = controller.nameInputController.text.trim();
                    if (trimmed.isEmpty) {
                      AppEasyLoading.showError('Please enter a member name.');
                      return;
                    }
                    final ok = isEdit
                        ? await controller.updateMemberAsync(
                            existing!.id,
                            trimmed,
                          )
                        : await controller.addMemberAsync(trimmed);
                    if (ok && context.mounted) {
                      Navigator.pop(context);
                    }
                  },
          ),
        ),
      ],
    );
  }
}
