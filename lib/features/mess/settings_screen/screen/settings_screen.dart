import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/khata_colors.dart';
import '../../../../core/utils/app_easy_loading.dart';
import '../../../../core/widgets/khata_widgets.dart';
import '../../../../data/models/group_model.dart';
import '../../../../data/models/membership_model.dart';
import '../controller/settings_screen_controller.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = SettingsScreenController.instance;
    final gutter = KhataConstrainedBody.horizontalGutter(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: KhataConstrainedBody(
        child: Obx(() {
          final busy = controller.isBusy.value;
          final displayName = controller.userDisplayName;
          final email = controller.userEmail;
          final roleLabel = controller.userRoleLabel;
          final isManager = controller.isManager;
          final canManageGroups = controller.canManageGroups;
          final activeGroup = controller.activeGroup;
          final groupSettings = controller.activeGroupSettings;
          final groups = controller.userGroups;
          final hasMultipleGroups = controller.hasMultipleGroups;
          final khata = context.khata;
          final textTheme = context.khataText;

          return ListView(
            padding: EdgeInsets.fromLTRB(
              gutter,
              KhataSpace.sm,
              gutter,
              KhataSpace.xxl,
            ),
            children: [
              // Account Profile Banner
              const KhataSectionHeader(eyebrow: 'Profile', title: 'Account'),
              const SizedBox(height: KhataSpace.md),
              KhataLedgerSheet(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(KhataSpace.lg),
                    child: Row(
                      children: [
                        KhataAvatar(
                          name: displayName,
                          radius: 22,
                          tone: isManager
                              ? KhataBadgeTone.primary
                              : KhataBadgeTone.neutral,
                        ),
                        const SizedBox(width: KhataSpace.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                displayName,
                                style: textTheme.titleMedium,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (email.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text(
                                  email,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: khata.mutedForeground,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: KhataSpace.sm),
                        KhataBadge(
                          label: roleLabel,
                          tone: isManager
                              ? KhataBadgeTone.primary
                              : KhataBadgeTone.neutral,
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(KhataSpace.lg),
                    child: KhataButton.secondary(
                      label: 'Sign Out',
                      icon: Icons.logout_outlined,
                      fullWidth: true,
                      onPressed: busy
                          ? null
                          : () => _showSignOutConfirm(context, controller),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: KhataSpace.xl),

              // Mess Group Section
              const KhataSectionHeader(
                eyebrow: 'Cloud Workspace',
                title: 'Mess Group',
              ),
              const SizedBox(height: KhataSpace.md),
              KhataLedgerSheet(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(KhataSpace.lg),
                    child: activeGroup == null
                        ? (canManageGroups
                              ? Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Text(
                                      'Create your cloud mess group to manage members and settings.',
                                      style: textTheme.bodySmall?.copyWith(
                                        color: khata.mutedForeground,
                                      ),
                                    ),
                                    const SizedBox(height: KhataSpace.lg),
                                    KhataButton.primary(
                                      label: 'Create Mess Group',
                                      icon: Icons.group_add_outlined,
                                      onPressed: busy
                                          ? null
                                          : () => _showCreateGroupDialog(
                                              context,
                                              controller,
                                            ),
                                    ),
                                  ],
                                )
                              : Text(
                                  'Ask your Mess Manager to invite or approve your account.',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: khata.mutedForeground,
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
                                  onChanged: busy
                                      ? null
                                      : controller.switchGroup,
                                ),
                                const SizedBox(height: KhataSpace.md),
                              ],
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      activeGroup.name,
                                      style: textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: KhataSpace.sm),
                                  KhataBadge(
                                    label: activeGroup.status.label,
                                    tone: activeGroup.isActive
                                        ? KhataBadgeTone.advance
                                        : KhataBadgeTone.neutral,
                                  ),
                                ],
                              ),
                              const SizedBox(height: KhataSpace.xs),
                              Text(
                                'Members: ${activeGroup.memberCount} · Currency: ${groupSettings?.currencySymbol ?? '৳'}',
                                style: textTheme.bodySmall?.copyWith(
                                  color: khata.mutedForeground,
                                ),
                              ),
                              if (groupSettings?.activeInviteCode != null &&
                                  groupSettings!
                                      .activeInviteCode!
                                      .isNotEmpty) ...[
                                const SizedBox(height: KhataSpace.md),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: KhataSpace.md,
                                    vertical: KhataSpace.sm,
                                  ),
                                  decoration: BoxDecoration(
                                    color: khata.mealBg,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: khata.meal.withValues(alpha: 0.3),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.vpn_key_outlined,
                                        size: 18,
                                        color: khata.meal,
                                      ),
                                      const SizedBox(width: KhataSpace.sm),
                                      Expanded(
                                        child: Text(
                                          'Invite Code: ${groupSettings.activeInviteCode}',
                                          style: context.khataAmountStyle(
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w800,
                                            color: khata.meal,
                                            letterSpacing: 1.0,
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        onPressed: () async {
                                          await Clipboard.setData(
                                            ClipboardData(
                                              text: groupSettings
                                                  .activeInviteCode!,
                                            ),
                                          );
                                          await AppEasyLoading.showSuccess(
                                            'Invitation code copied.',
                                          );
                                        },
                                        tooltip: 'Copy Invite Code',
                                        icon: Icon(
                                          Icons.copy,
                                          size: 18,
                                          color: khata.meal,
                                        ),
                                        visualDensity: VisualDensity.compact,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                              if (canManageGroups) ...[
                                const SizedBox(height: KhataSpace.lg),
                                KhataButton.secondary(
                                  label: 'Edit Group Settings',
                                  icon: Icons.edit_outlined,
                                  fullWidth: true,
                                  onPressed: busy
                                      ? null
                                      : () => _showEditGroupDialog(
                                          context,
                                          controller,
                                          activeGroup,
                                          groupSettings,
                                        ),
                                ),
                                if (controller.canManageInvitations) ...[
                                  const SizedBox(height: KhataSpace.sm),
                                  KhataButton.primary(
                                    label: 'Invitations & Approvals',
                                    icon: Icons.vpn_key_outlined,
                                    onPressed: busy
                                        ? null
                                        : controller.openInvitationsScreen,
                                  ),
                                ],
                                if (controller.canTransferManager) ...[
                                  const SizedBox(height: KhataSpace.sm),
                                  KhataButton.secondary(
                                    label: 'Transfer Manager Role',
                                    icon: Icons.swap_horiz_rounded,
                                    fullWidth: true,
                                    onPressed: busy
                                        ? null
                                        : () => _showTransferManagerSheet(
                                            context,
                                            controller,
                                            activeGroup,
                                          ),
                                  ),
                                ],
                              ],
                            ],
                          ),
                  ),
                ],
              ),
              const SizedBox(height: KhataSpace.xxl),
              Center(
                child: Column(
                  children: [
                    Text(
                      'Developed by Shahria',
                      style: textTheme.bodySmall?.copyWith(
                        color: khata.mutedForeground,
                      ),
                    ),
                    const SizedBox(height: KhataSpace.xs),
                    Text(
                      'Version 2.5',
                      style: textTheme.labelSmall?.copyWith(
                        color: khata.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Future<void> _showCreateGroupDialog(
    BuildContext context,
    SettingsScreenController controller,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (_) => _CreateGroupDialog(controller: controller),
    );
  }

  Future<void> _showEditGroupDialog(
    BuildContext context,
    SettingsScreenController controller,
    GroupModel group,
    GroupSettingsModel? settings,
  ) async {
    controller.prepareEditGroupStatus(group.status);
    await showDialog<void>(
      context: context,
      builder: (_) => _EditGroupDialog(
        controller: controller,
        group: group,
        settings: settings,
      ),
    );
  }

  Future<void> _showTransferManagerSheet(
    BuildContext context,
    SettingsScreenController controller,
    GroupModel group,
  ) async {
    final candidates = await controller.fetchTransferCandidates();
    if (!context.mounted) return;

    if (candidates.isEmpty) {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('No Eligible Members'),
          content: const Text(
            'Only active members who joined with a registered app account can become Manager. Share your invite code so members can join first.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return;
    }

    final selected = await showModalBottomSheet<MembershipModel>(
      context: context,
      builder: (sheetContext) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, KhataSpace.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              KhataSheetHeader(
                title: 'Transfer Manager Role',
                subtitle:
                    'Choose an active registered member to manage ${group.name}. You will stay in the group as a regular Member.',
              ),
              const SizedBox(height: KhataSpace.md),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: candidates.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (_, index) {
                    final member = candidates[index];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: KhataAvatar(
                        name: member.displayName,
                        radius: 18,
                      ),
                      title: Text(member.displayName),
                      subtitle: member.email != null
                          ? Text(member.email!)
                          : null,
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.pop(sheetContext, member),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (selected == null || !context.mounted) return;

    final confirmed = await showKhataConfirmDialog(
      context: context,
      title: 'Transfer Manager Role?',
      message:
          'Transfer management of "${group.name}" to ${selected.displayName}? You will remain a regular Member with all your meal and payment history intact, and ${selected.displayName} will have full Manager control.',
      confirmLabel: 'Transfer',
      isDestructive: true,
    );
    if (confirmed) {
      await controller.transferManagerRole(selected);
    }
  }

  Future<void> _showSignOutConfirm(
    BuildContext context,
    SettingsScreenController controller,
  ) async {
    final confirmed = await showKhataConfirmDialog(
      context: context,
      title: 'Sign Out?',
      message:
          'You will be returned to the sign-in screen. Local data stored on this device will remain intact.',
      confirmLabel: 'Sign Out',
    );
    if (confirmed) {
      await controller.signOut();
    }
  }
}

class _CreateGroupDialog extends StatefulWidget {
  final SettingsScreenController controller;

  const _CreateGroupDialog({required this.controller});

  @override
  State<_CreateGroupDialog> createState() => _CreateGroupDialogState();
}

class _CreateGroupDialogState extends State<_CreateGroupDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _currencyController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _currencyController = TextEditingController(text: '৳');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _currencyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Create Mess Group'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Group Name'),
            ),
            const SizedBox(height: KhataSpace.md),
            TextField(
              controller: _currencyController,
              decoration: const InputDecoration(labelText: 'Currency Symbol'),
            ),
          ],
        ),
      ),
      actions: [
        Obx(
          () => TextButton(
            onPressed: widget.controller.isBusy.value
                ? null
                : () {
                    FocusScope.of(context).unfocus();
                    Navigator.pop(context);
                  },
            child: const Text('Cancel'),
          ),
        ),
        Obx(
          () => KhataButton(
            label: 'Create',
            isLoading: widget.controller.isBusy.value,
            onPressed: widget.controller.isBusy.value
                ? null
                : () async {
                    FocusScope.of(context).unfocus();
                    final created = await widget.controller.createMessGroup(
                      name: _nameController.text,
                      currencySymbol: _currencyController.text,
                    );
                    if (created && context.mounted) {
                      Navigator.pop(context);
                    }
                  },
          ),
        ),
      ],
    );
  }
}

class _EditGroupDialog extends StatefulWidget {
  final SettingsScreenController controller;
  final GroupModel group;
  final GroupSettingsModel? settings;

  const _EditGroupDialog({
    required this.controller,
    required this.group,
    required this.settings,
  });

  @override
  State<_EditGroupDialog> createState() => _EditGroupDialogState();
}

class _EditGroupDialogState extends State<_EditGroupDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _currencyController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.group.name);
    _currencyController = TextEditingController(
      text: widget.settings?.currencySymbol ?? '৳',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _currencyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Group Settings'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Group Name'),
            ),
            const SizedBox(height: KhataSpace.md),
            TextField(
              controller: _currencyController,
              decoration: const InputDecoration(labelText: 'Currency Symbol'),
            ),
            const SizedBox(height: KhataSpace.md),
            Obx(
              () => DropdownButtonFormField<GroupStatus>(
                initialValue: widget.controller.editingGroupStatus.value,
                decoration: const InputDecoration(labelText: 'Group Status'),
                items: GroupStatus.values
                    .map(
                      (status) => DropdownMenuItem<GroupStatus>(
                        value: status,
                        child: Text(status.label),
                      ),
                    )
                    .toList(),
                onChanged: widget.controller.setEditingGroupStatus,
              ),
            ),
          ],
        ),
      ),
      actions: [
        Obx(
          () => TextButton(
            onPressed: widget.controller.isBusy.value
                ? null
                : () {
                    FocusScope.of(context).unfocus();
                    Navigator.pop(context);
                  },
            child: const Text('Cancel'),
          ),
        ),
        Obx(
          () => KhataButton(
            label: 'Save',
            isLoading: widget.controller.isBusy.value,
            onPressed: widget.controller.isBusy.value
                ? null
                : () async {
                    FocusScope.of(context).unfocus();
                    final saved = await widget.controller.updateMessGroup(
                      name: _nameController.text,
                      currencySymbol: _currencyController.text,
                      status: widget.controller.editingGroupStatus.value,
                    );
                    if (saved && context.mounted) {
                      Navigator.pop(context);
                    }
                  },
          ),
        ),
      ],
    );
  }
}
