import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/app_easy_loading.dart';
import '../../../../core/widgets/mess_widgets.dart';
import '../../../../data/models/mess_models.dart';
import '../controller/members_screen_controller.dart';

class MembersScreen extends StatelessWidget {
  const MembersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = MembersScreenController.instance;

    return Obx(() {
      final canManage = controller.canManageMembers;
      final canOpenInvitations = controller.canOpenInvitations;
      final memberList = controller.members;
      return Scaffold(
        appBar: AppBar(
          title: const Text('Members'),
          actions: canOpenInvitations
              ? [
                  IconButton(
                    icon: const Icon(Icons.vpn_key_outlined),
                    tooltip: 'Invitations & Approvals',
                    onPressed: controller.openInvitations,
                  ),
                ]
              : null,
        ),
        floatingActionButton: canManage
            ? FloatingActionButton(
                onPressed: () => _showAddDialog(context, controller),
                child: const Icon(Icons.add),
              )
            : null,
        body: memberList.isEmpty
            ? const AppEmptyHint(message: 'No members yet.\nTap + to add.')
            : canManage
            ? ReorderableListView.builder(
                padding: const EdgeInsets.all(8),
                itemCount: memberList.length,
                itemBuilder: (_, int index) => _buildMemberCard(
                  context,
                  controller,
                  memberList[index],
                  canManage: true,
                ),
                onReorderItem: controller.reorderMembers,
              )
            : ListView.builder(
                padding: const EdgeInsets.all(8),
                itemCount: memberList.length,
                itemBuilder: (_, int index) => _buildMemberCard(
                  context,
                  controller,
                  memberList[index],
                  canManage: false,
                ),
              ),
      );
    });
  }

  Widget _buildMemberCard(
    BuildContext context,
    MembersScreenController controller,
    Member member, {
    required bool canManage,
  }) {
    return Card(
      key: ValueKey(member.id),
      margin: const EdgeInsets.only(bottom: 6),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.primary,
          child: Text(
            (member.name.isNotEmpty ? member.name[0] : '?').toUpperCase(),
            style: const TextStyle(color: Colors.white),
          ),
        ),
        title: Text(member.name),
        trailing: canManage
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, size: 20),
                    onPressed: () =>
                        _showEditDialog(context, controller, member),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.delete_outline,
                      size: 20,
                      color: Colors.red,
                    ),
                    onPressed: () =>
                        _showDeleteConfirm(context, controller, member),
                  ),
                ],
              )
            : null,
      ),
    );
  }

  Future<void> _showAddDialog(
    BuildContext context,
    MembersScreenController controller,
  ) async {
    final TextEditingController textController = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add Member'),
        content: TextField(
          controller: textController,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (textController.text.trim().isEmpty) {
                AppEasyLoading.showError('Please enter a member name.');
                return;
              }
              Navigator.pop(context);
              controller.addMember(textController.text.trim());
              AppEasyLoading.showSuccess('Member added.');
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
    textController.dispose();
  }

  Future<void> _showEditDialog(
    BuildContext context,
    MembersScreenController controller,
    Member member,
  ) async {
    final TextEditingController textController = TextEditingController(
      text: member.name,
    );
    await showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit Member'),
        content: TextField(
          controller: textController,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (textController.text.trim().isEmpty) {
                AppEasyLoading.showError('Please enter a member name.');
                return;
              }
              Navigator.pop(context);
              controller.updateMember(member.id, textController.text.trim());
              AppEasyLoading.showSuccess('Member updated.');
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    textController.dispose();
  }

  void _showDeleteConfirm(
    BuildContext context,
    MembersScreenController controller,
    Member member,
  ) {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Member?'),
        content: Text(
          'Remove "${member.name}"? All meal and payment records for this member will also be removed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(context);
              controller.deleteMember(member.id);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
