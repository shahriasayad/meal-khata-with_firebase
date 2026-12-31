import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/khata_formatters.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/localization/locale_controller.dart';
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
    final localeController = LocaleController.instance;
    final gutter = KhataConstrainedBody.horizontalGutter(context);
    final l10n = context.l10n;
    final locale = context.khataLocale;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: KhataConstrainedBody(
        child: Obx(() {
          final busy = controller.isBusy.value;
          final displayName = controller.userDisplayName;
          final email = controller.userEmail;
          final isManager = controller.isManager;
          final roleLabel = isManager ? l10n.roleManager : l10n.roleMember;
          final canManageGroups = controller.canManageGroups;
          final activeGroup = controller.activeGroup;
          final groupSettings = controller.activeGroupSettings;
          final groups = controller.userGroups;
          final hasMultipleGroups = controller.hasMultipleGroups;
          final currentLangCode = localeController.locale.value.languageCode;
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
              KhataSectionHeader(
                eyebrow: l10n.profileEyebrow,
                title: l10n.accountTitle,
              ),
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
                      label: l10n.signOut,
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

              // Language Switcher Section (persisted locally via Hive)
              KhataSectionHeader(
                eyebrow: l10n.preferencesEyebrow,
                title: l10n.languageTitle,
              ),
              const SizedBox(height: KhataSpace.md),
              KhataLedgerSheet(
                dividerIndent: 60,
                children: [
                  _LanguageOptionRow(
                    code: 'en',
                    title: l10n.languageEnglish,
                    subtitle: l10n.languageEnglishSubtitle,
                    selected: currentLangCode == 'en',
                    onTap: () => controller.changeLanguage('en'),
                  ),
                  _LanguageOptionRow(
                    code: 'bn',
                    title: l10n.languageBangla,
                    subtitle: l10n.languageBanglaSubtitle,
                    selected: currentLangCode == 'bn',
                    onTap: () => controller.changeLanguage('bn'),
                  ),
                ],
              ),

              const SizedBox(height: KhataSpace.xl),

              // Mess Group Section
              KhataSectionHeader(
                eyebrow: l10n.cloudWorkspaceEyebrow,
                title: l10n.messGroupTitle,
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
                                      l10n.createCloudGroupMessage,
                                      style: textTheme.bodySmall?.copyWith(
                                        color: khata.mutedForeground,
                                      ),
                                    ),
                                    const SizedBox(height: KhataSpace.lg),
                                    KhataButton.primary(
                                      label: l10n.createMessGroup,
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
                                  l10n.askManagerForInviteMessage,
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
                                  decoration: InputDecoration(
                                    labelText: l10n.activeGroupLabel,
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
                                    label: activeGroup.status.localizedLabel(
                                      l10n,
                                    ),
                                    tone: activeGroup.isActive
                                        ? KhataBadgeTone.advance
                                        : KhataBadgeTone.neutral,
                                  ),
                                ],
                              ),
                              const SizedBox(height: KhataSpace.xs),
                              Text(
                                l10n.membersAndCurrencyMeta(
                                  KhataFormatters.formatInt(
                                    activeGroup.memberCount,
                                    locale,
                                  ),
                                  groupSettings?.currencySymbol ?? '৳',
                                ),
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
                                          l10n.inviteCodeDisplay(
                                            groupSettings.activeInviteCode!,
                                          ),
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
                                            l10n.invitationCodeCopied,
                                          );
                                        },
                                        tooltip: l10n.copyInviteCodeTooltip,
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
                                  label: l10n.editGroupSettings,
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
                                    label: l10n.invitationsAndApprovalsTitle,
                                    icon: Icons.vpn_key_outlined,
                                    onPressed: busy
                                        ? null
                                        : controller.openInvitationsScreen,
                                  ),
                                ],
                                if (controller.canTransferManager) ...[
                                  const SizedBox(height: KhataSpace.sm),
                                  KhataButton.secondary(
                                    label: l10n.transferManagerRole,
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
                      l10n.developedBy,
                      style: textTheme.bodySmall?.copyWith(
                        color: khata.mutedForeground,
                      ),
                    ),
                    const SizedBox(height: KhataSpace.xs),
                    Text(
                      l10n.appVersion,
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
    final l10n = context.l10n;

    if (candidates.isEmpty) {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(l10n.noEligibleMembersTitle),
          content: Text(l10n.noEligibleMembersMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(l10n.ok),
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
                title: l10n.transferManagerRole,
                subtitle: l10n.transferManagerSubtitle(group.name),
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
      title: l10n.transferManagerConfirmTitle,
      message: l10n.transferManagerConfirmMessage(
        group.name,
        selected.displayName,
      ),
      confirmLabel: l10n.transfer,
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
    final l10n = context.l10n;
    final confirmed = await showKhataConfirmDialog(
      context: context,
      title: l10n.signOutConfirmTitle,
      message: l10n.signOutConfirmMessage,
      confirmLabel: l10n.signOut,
    );
    if (confirmed) {
      await controller.signOut();
    }
  }
}

class _LanguageOptionRow extends StatelessWidget {
  final String code;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _LanguageOptionRow({
    required this.code,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final textTheme = context.khataText;

    return Semantics(
      button: true,
      selected: selected,
      label: '$title, $subtitle',
      child: InkWell(
        onTap: onTap,
        splashColor: khata.primaryInk.withValues(alpha: 0.06),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 60),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: KhataSpace.lg,
              vertical: KhataSpace.md,
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected ? khata.primarySoft : khata.muted,
                    borderRadius: BorderRadius.circular(KhataRadius.control),
                    border: Border.all(
                      color: selected
                          ? khata.primaryInk.withValues(alpha: 0.3)
                          : khata.border,
                    ),
                  ),
                  child: Text(
                    code == 'bn' ? 'বাং' : 'EN',
                    style: textTheme.labelMedium?.copyWith(
                      color: selected
                          ? khata.primaryInk
                          : khata.mutedForeground,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0,
                    ),
                  ),
                ),
                const SizedBox(width: KhataSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleMedium?.copyWith(
                          color: selected
                              ? khata.primaryInk
                              : khata.foreground,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w600,
                        ),
                      ),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: khata.mutedForeground,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: KhataSpace.sm),
                Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  size: 22,
                  color: selected ? khata.primaryInk : khata.mutedForeground,
                ),
              ],
            ),
          ),
        ),
      ),
    );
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
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.createMessGroup),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(labelText: l10n.groupNameLabel),
            ),
            const SizedBox(height: KhataSpace.md),
            TextField(
              controller: _currencyController,
              decoration: InputDecoration(labelText: l10n.currencySymbolLabel),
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
            child: Text(l10n.cancel),
          ),
        ),
        Obx(
          () => KhataButton(
            label: l10n.create,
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
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.editGroupSettings),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(labelText: l10n.groupNameLabel),
            ),
            const SizedBox(height: KhataSpace.md),
            TextField(
              controller: _currencyController,
              decoration: InputDecoration(labelText: l10n.currencySymbolLabel),
            ),
            const SizedBox(height: KhataSpace.md),
            Obx(
              () => DropdownButtonFormField<GroupStatus>(
                initialValue: widget.controller.editingGroupStatus.value,
                decoration: InputDecoration(labelText: l10n.groupStatusLabel),
                items: GroupStatus.values
                    .map(
                      (status) => DropdownMenuItem<GroupStatus>(
                        value: status,
                        child: Text(status.localizedLabel(l10n)),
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
            child: Text(l10n.cancel),
          ),
        ),
        Obx(
          () => KhataButton(
            label: l10n.save,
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
