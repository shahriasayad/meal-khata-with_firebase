import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../data/models/group_model.dart';
import '../controller/settings_screen_controller.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = SettingsScreenController.instance;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Obx(() {
        final busy = controller.isBusy.value;
        final displayName = controller.userDisplayName;
        final email = controller.userEmail;
        final roleLabel = controller.userRoleLabel;
        final isManager = controller.isManager;
        final canManageGroups = controller.canManageGroups;
        final canManageData = controller.canManageData;
        final activeGroup = controller.activeGroup;
        final groupSettings = controller.activeGroupSettings;
        final groups = controller.userGroups;
        final hasMultipleGroups = controller.hasMultipleGroups;
        final initial = displayName.isNotEmpty
            ? displayName[0].toUpperCase()
            : '?';

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _SectionCard(
              title: 'Account',
              subtitle: 'Signed in with Firebase Authentication.',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Theme.of(
                          context,
                        ).colorScheme.onPrimary,
                        child: Text(
                          initial,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              displayName,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (email.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                email,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isManager
                              ? AppColors.primary.withValues(alpha: 0.14)
                              : Theme.of(
                                  context,
                                ).colorScheme.secondaryContainer,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          roleLabel,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: isManager
                                ? AppColors.primary
                                : Theme.of(
                                    context,
                                  ).colorScheme.onSecondaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    onPressed: busy
                        ? null
                        : () => _showSignOutConfirm(context, controller),
                    icon: const Icon(Icons.logout_outlined),
                    label: const Text('Sign Out'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _SectionCard(
              title: 'Mess Group',
              subtitle: activeGroup == null
                  ? (canManageGroups
                        ? 'Create your cloud mess group to manage members and settings.'
                        : 'You are not assigned to an active mess group yet.')
                  : 'Cloud group details and membership context.',
              child: activeGroup == null
                  ? (canManageGroups
                        ? FilledButton.icon(
                            onPressed: busy
                                ? null
                                : () => _showCreateGroupDialog(
                                    context,
                                    controller,
                                  ),
                            icon: const Icon(Icons.group_add_outlined),
                            label: const Text('Create Mess Group'),
                          )
                        : Text(
                            'Ask your Mess Manager to invite or approve your account.',
                            style: TextStyle(
                              fontSize: 12,
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurfaceVariant,
                            ),
                          ))
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (hasMultipleGroups) ...[
                          DropdownButtonFormField<String>(
                            initialValue: activeGroup.id,
                            decoration: const InputDecoration(
                              labelText: 'Active Group',
                            ),
                            items: groups
                                .map(
                                  (group) => DropdownMenuItem<String>(
                                    value: group.id,
                                    child: Text(group.name),
                                  ),
                                )
                                .toList(),
                            onChanged: busy ? null : controller.switchGroup,
                          ),
                          const SizedBox(height: 12),
                        ],
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                activeGroup.name,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: activeGroup.isActive
                                    ? AppColors.primary.withValues(alpha: 0.14)
                                    : Theme.of(
                                        context,
                                      ).colorScheme.secondaryContainer,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                activeGroup.status.label,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: activeGroup.isActive
                                      ? AppColors.primary
                                      : Theme.of(
                                          context,
                                        ).colorScheme.onSecondaryContainer,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Members: ${activeGroup.memberCount}  •  Currency: ${groupSettings?.currencySymbol ?? '৳'}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                          ),
                        ),
                        if (canManageGroups) ...[
                          const SizedBox(height: 14),
                          OutlinedButton.icon(
                            onPressed: busy
                                ? null
                                : () => _showEditGroupDialog(
                                    context,
                                    controller,
                                    activeGroup,
                                    groupSettings,
                                  ),
                            icon: const Icon(Icons.edit_outlined),
                            label: const Text('Edit Group Settings'),
                          ),
                          if (controller.canManageInvitations) ...[
                            const SizedBox(height: 10),
                            FilledButton.tonalIcon(
                              onPressed: busy
                                  ? null
                                  : controller.openInvitationsScreen,
                              icon: const Icon(Icons.vpn_key_outlined),
                              label: const Text('Invitations & Approvals'),
                            ),
                          ],
                          if (canManageData) ...[
                            const SizedBox(height: 10),
                            OutlinedButton.icon(
                              onPressed: busy
                                  ? null
                                  : () => _showMigrationConfirm(
                                      context,
                                      controller,
                                    ),
                              icon: const Icon(Icons.cloud_upload_outlined),
                              label: const Text('Migrate Local Data to Cloud'),
                            ),
                          ],
                        ],
                      ],
                    ),
            ),
            if (canManageData) ...[
              const SizedBox(height: 16),
              _SectionCard(
                title: 'Backup & Restore',
                subtitle: 'Keep an offline copy of every saved record.',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: busy ? null : controller.exportBackup,
                            icon: const Icon(Icons.save_outlined),
                            label: const Text('Save Backup'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton.tonalIcon(
                            onPressed: busy ? null : controller.shareBackup,
                            icon: const Icon(Icons.share_outlined),
                            label: const Text('Share Backup'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: busy ? null : controller.restoreBackup,
                      icon: const Icon(Icons.restore_outlined),
                      label: const Text('Restore Backup'),
                    ),
                    if (busy) ...[
                      const SizedBox(height: 12),
                      const LinearProgressIndicator(minHeight: 2),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _SectionCard(
                title: 'Danger Zone',
                subtitle: 'Reset everything stored on this device.',
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.error,
                    foregroundColor: Theme.of(context).colorScheme.onError,
                  ),
                  onPressed: () => _showWipeConfirm(context, controller),
                  icon: const Icon(Icons.delete_forever_outlined),
                  label: const Text('Wipe All Data'),
                ),
              ),
            ],
            const SizedBox(height: 48),
            Center(
              child: Column(
                children: [
                  Text(
                    'Developed by Shahria Sayad Oishorjo',
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Version 2.5',
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
        );
      }),
    );
  }

  Future<void> _showCreateGroupDialog(
    BuildContext context,
    SettingsScreenController controller,
  ) async {
    final nameController = TextEditingController();
    final currencyController = TextEditingController(text: '৳');

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Create Mess Group'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Group Name',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: currencyController,
                decoration: const InputDecoration(
                  labelText: 'Currency Symbol',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              FocusScope.of(dialogContext).unfocus();
              Navigator.pop(dialogContext);
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              FocusScope.of(dialogContext).unfocus();
              final created = await controller.createMessGroup(
                name: nameController.text,
                currencySymbol: currencyController.text,
              );
              if (created && dialogContext.mounted) {
                Navigator.pop(dialogContext);
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  Future<void> _showEditGroupDialog(
    BuildContext context,
    SettingsScreenController controller,
    GroupModel group,
    GroupSettingsModel? settings,
  ) async {
    final nameController = TextEditingController(text: group.name);
    final currencyController = TextEditingController(
      text: settings?.currencySymbol ?? '৳',
    );
    controller.prepareEditGroupStatus(group.status);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit Group Settings'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Group Name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: currencyController,
                decoration: const InputDecoration(labelText: 'Currency Symbol'),
              ),
              const SizedBox(height: 12),
              Obx(
                () => DropdownButtonFormField<GroupStatus>(
                  initialValue: controller.editingGroupStatus.value,
                  decoration: const InputDecoration(labelText: 'Group Status'),
                  items: GroupStatus.values
                      .map(
                        (status) => DropdownMenuItem<GroupStatus>(
                          value: status,
                          child: Text(status.label),
                        ),
                      )
                      .toList(),
                  onChanged: controller.setEditingGroupStatus,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              FocusScope.of(dialogContext).unfocus();
              Navigator.pop(dialogContext);
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              FocusScope.of(dialogContext).unfocus();
              final saved = await controller.updateMessGroup(
                name: nameController.text,
                currencySymbol: currencyController.text,
                status: controller.editingGroupStatus.value,
              );
              if (saved && dialogContext.mounted) {
                Navigator.pop(dialogContext);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showMigrationConfirm(
    BuildContext context,
    SettingsScreenController controller,
  ) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Migrate Local Data to Firestore?'),
        content: const Text(
          'A verified backup of your Hive data will be created first, then records will be uploaded to your active Mess Group and verified. Original local Hive data will not be deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              controller.migrateLocalHiveToFirestore();
            },
            child: const Text('Start Migration'),
          ),
        ],
      ),
    );
  }

  void _showSignOutConfirm(
    BuildContext context,
    SettingsScreenController controller,
  ) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sign Out?'),
        content: const Text(
          'You will be returned to the sign-in screen. Local data stored on this device will remain intact.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              controller.signOut();
            },
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }

  void _showWipeConfirm(
    BuildContext context,
    SettingsScreenController controller,
  ) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Wipe All Data?'),
        content: const Text(
          'This will permanently delete all members, meals, expenses, payments, categories, and notes. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () {
              Navigator.pop(dialogContext);
              controller.wipeAllData();
            },
            child: const Text('Wipe'),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget child;

  const _SectionCard({required this.title, required this.child, this.subtitle});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 6),
            Text(
              subtitle!,
              style: TextStyle(
                fontSize: 12,
                color: colorScheme.onSurfaceVariant,
                height: 1.35,
              ),
            ),
          ],
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}
