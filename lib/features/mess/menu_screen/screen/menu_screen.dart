import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/khata_formatters.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/permissions/role_permissions.dart';
import '../../../../core/theme/khata_colors.dart';
import '../../../../core/widgets/khata_widgets.dart';
import '../../../auth/view_models/auth_view_model.dart';
import '../../../notes/screen/notes_screen.dart';
import '../../categories_screen/screen/categories_screen.dart';
import '../../contribution_history/screen/contribution_history_screen.dart';
import '../../invitations_screen/controller/invitations_screen_controller.dart';
import '../../invitations_screen/screen/invitations_screen.dart';
import '../../meal_history_report/screen/meal_history_report_screen.dart';
import '../../members_screen/screen/members_screen.dart';
import '../../settings_screen/screen/settings_screen.dart';
import '../../summary_screen/screen/summary_screen.dart';
import '../../view_models/mess_view_model.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthViewModel>();
    final gutter = KhataConstrainedBody.horizontalGutter(context);
    final khata = context.khata;
    final l10n = context.l10n;
    final locale = context.khataLocale;

    return Scaffold(
      body: SafeArea(
        child: KhataConstrainedBody(
          child: Obx(() {
            final bool canInvite =
                auth.hasPermission(AppPermission.manageInvitations) &&
                auth.hasActiveGroup;
            final group = auth.activeGroup.value;
            final groupName = group?.name;
            final messVm = Get.isRegistered<MessViewModel>()
                ? Get.find<MessViewModel>()
                : null;
            final int liveMemberCount =
                (messVm != null && messVm.isUsingFirestoreMembers)
                ? messVm.members.length
                : (group?.memberCount ?? 0);
            final userName = auth.displayName;
            final isManager = auth.isManager;
            final roleLabel = isManager ? l10n.roleManager : l10n.roleMember;
            final formattedMemberCount = KhataFormatters.formatInt(
              liveMemberCount,
              locale,
            );
            final memberCountLabel = liveMemberCount == 1
                ? l10n.memberCountSingle(formattedMemberCount)
                : l10n.membersCountFormatted(formattedMemberCount);

            return ListView(
              padding: EdgeInsets.fromLTRB(
                gutter,
                KhataSpace.md,
                gutter,
                KhataSpace.xxl,
              ),
              children: [
                // 1. Editorial Workspace Identity Banner
                Container(
                  padding: const EdgeInsets.all(KhataSpace.lg),
                  decoration: BoxDecoration(
                    color: khata.masthead,
                    borderRadius: BorderRadius.circular(KhataRadius.bento),
                    border: Border.all(color: khata.mastheadBorder),
                    boxShadow: khata.cardShadow,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: khata.mastheadSurface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: khata.mastheadBorder),
                        ),
                        child: Text(
                          userName.trim().isNotEmpty
                              ? userName.trim()[0].toUpperCase()
                              : 'M',
                          style: context.khataText.titleLarge?.copyWith(
                            color: khata.mastheadForeground,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: KhataSpace.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              userName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.khataText.titleMedium?.copyWith(
                                color: khata.mastheadForeground,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              groupName != null && groupName.isNotEmpty
                                  ? '$groupName · $memberCountLabel'
                                  : l10n.mealKhataWorkspace,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.khataText.bodySmall?.copyWith(
                                color: khata.mastheadMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: KhataSpace.sm),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: isManager
                              ? khata.primarySoft
                              : khata.mastheadSurface,
                          borderRadius: BorderRadius.circular(KhataRadius.pill),
                          border: Border.all(
                            color: isManager
                                ? khata.primaryInk.withValues(alpha: 0.2)
                                : khata.mastheadBorder,
                          ),
                        ),
                        child: Text(
                          roleLabel,
                          style: context.khataText.labelMedium?.copyWith(
                            color: isManager
                                ? khata.primaryInk
                                : khata.mastheadMuted,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: KhataSpace.xl),

                // 2. Reports & Exports Visual Strip
                KhataSectionHeader(
                  eyebrow: l10n.reportsAndAuditsEyebrow,
                  title: l10n.statementsTitle,
                ),
                const SizedBox(height: KhataSpace.md),
                Row(
                  children: [
                    Expanded(
                      child: _FeatureReportTile(
                        title: l10n.summary,
                        subtitle: l10n.pdfBalanceSubtitle,
                        icon: Icons.summarize_outlined,
                        accent: khata.primaryInk,
                        accentBg: khata.primarySoft,
                        onTap: () => Get.to(() => const SummaryScreen()),
                      ),
                    ),
                    const SizedBox(width: KhataSpace.sm),
                    Expanded(
                      child: _FeatureReportTile(
                        title: l10n.mealHistoryTitle,
                        subtitle: l10n.dailyMatrixSubtitle,
                        icon: Icons.table_view_outlined,
                        accent: khata.meal,
                        accentBg: khata.mealBg,
                        onTap: () =>
                            Get.to(() => const MealHistoryReportScreen()),
                      ),
                    ),
                    const SizedBox(width: KhataSpace.sm),
                    Expanded(
                      child: _FeatureReportTile(
                        title: l10n.contributionsTitle,
                        subtitle: l10n.depositLogSubtitle,
                        icon: Icons.history_outlined,
                        accent: khata.advance,
                        accentBg: khata.advanceBg,
                        onTap: () =>
                            Get.to(() => const ContributionHistoryScreen()),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: KhataSpace.xl),

                // 3. Group Directory Section
                KhataSectionHeader(
                  eyebrow: l10n.workspaceEyebrow,
                  title: l10n.groupSetupTitle,
                ),
                const SizedBox(height: KhataSpace.md),
                KhataLedgerSheet(
                  dividerIndent: 60,
                  children: [
                    _DirectoryRow(
                      title: l10n.membersTitle,
                      subtitle: l10n.membersDirectorySubtitle,
                      icon: Icons.people_outline,
                      accent: khata.primaryInk,
                      accentBg: khata.primarySoft,
                      onTap: () => Get.to(() => const MembersScreen()),
                    ),
                    _DirectoryRow(
                      title: l10n.categoriesTitle,
                      subtitle: l10n.categoriesDirectorySubtitle,
                      icon: Icons.label_outline,
                      accent: khata.expense,
                      accentBg: khata.expenseBg,
                      onTap: () => Get.to(() => const CategoriesScreen()),
                    ),
                    if (canInvite)
                      _DirectoryRow(
                        title: l10n.invitationsTitle,
                        subtitle: l10n.invitationsDirectorySubtitle,
                        icon: Icons.vpn_key_outlined,
                        accent: khata.meal,
                        accentBg: khata.mealBg,
                        onTap: () => Get.to(
                          () => const InvitationsScreen(),
                          binding: BindingsBuilder(() {
                            Get.lazyPut<InvitationsScreenController>(
                              () => InvitationsScreenController(),
                            );
                          }),
                        ),
                      ),
                  ],
                ),

                const SizedBox(height: KhataSpace.xl),

                // 4. Utilities & Preferences Section
                KhataSectionHeader(
                  eyebrow: l10n.preferencesEyebrow,
                  title: l10n.toolsAndAccountTitle,
                ),
                const SizedBox(height: KhataSpace.md),
                KhataLedgerSheet(
                  dividerIndent: 60,
                  children: [
                    _DirectoryRow(
                      title: l10n.noticeBoardTitle,
                      subtitle: l10n.noticeBoardSubtitle,
                      icon: Icons.campaign_outlined,
                      accent: khata.meal,
                      accentBg: khata.mealBg,
                      onTap: () => Get.to(() => const NotesScreen()),
                    ),
                    _DirectoryRow(
                      title: l10n.settingsTitle,
                      subtitle: l10n.settingsSubtitle,
                      icon: Icons.settings_outlined,
                      accent: khata.primaryInk,
                      accentBg: khata.primarySoft,
                      trailing: KhataBadge(
                        label: roleLabel,
                        tone: isManager
                            ? KhataBadgeTone.primary
                            : KhataBadgeTone.neutral,
                      ),
                      onTap: () => Get.to(() => const SettingsScreen()),
                    ),
                  ],
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}

class _FeatureReportTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final Color accentBg;
  final VoidCallback onTap;

  const _FeatureReportTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.accentBg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final textTheme = context.khataText;

    return KhataCard(
      onTap: onTap,
      radius: KhataRadius.card,
      padding: const EdgeInsets.all(KhataSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: accentBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: ExcludeSemantics(child: Icon(icon, size: 19, color: accent)),
          ),
          const SizedBox(height: KhataSpace.md),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.labelSmall?.copyWith(
              color: khata.mutedForeground,
              letterSpacing: 0,
            ),
          ),
        ],
      ),
    );
  }
}

class _DirectoryRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final Color accentBg;
  final Widget? trailing;
  final VoidCallback onTap;

  const _DirectoryRow({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.accentBg,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final textTheme = context.khataText;

    return InkWell(
      onTap: onTap,
      splashColor: accent.withValues(alpha: 0.06),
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
                decoration: BoxDecoration(
                  color: accentBg,
                  borderRadius: BorderRadius.circular(KhataRadius.control),
                ),
                child: ExcludeSemantics(
                  child: Icon(icon, size: 19, color: accent),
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
                      style: textTheme.titleMedium,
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
              if (trailing != null) ...[
                const SizedBox(width: KhataSpace.sm),
                trailing!,
              ],
              const SizedBox(width: KhataSpace.xs),
              ExcludeSemantics(
                child: Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: khata.mutedForeground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
