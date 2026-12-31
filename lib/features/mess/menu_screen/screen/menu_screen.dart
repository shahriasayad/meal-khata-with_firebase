import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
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
            final roleLabel = auth.roleLabel;
            final isManager = auth.isManager;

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
                                  ? '$groupName · $liveMemberCount ${liveMemberCount == 1 ? 'member' : 'members'}'
                                  : 'Meal Khata Workspace',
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
                const KhataSectionHeader(
                  eyebrow: 'Reports & Audits',
                  title: 'Statements',
                ),
                const SizedBox(height: KhataSpace.md),
                Row(
                  children: [
                    Expanded(
                      child: _FeatureReportTile(
                        title: 'Summary',
                        subtitle: 'PDF balance',
                        icon: Icons.summarize_outlined,
                        accent: khata.primaryInk,
                        accentBg: khata.primarySoft,
                        onTap: () => Get.to(() => const SummaryScreen()),
                      ),
                    ),
                    const SizedBox(width: KhataSpace.sm),
                    Expanded(
                      child: _FeatureReportTile(
                        title: 'Meal History',
                        subtitle: 'Daily matrix',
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
                        title: 'Contributions',
                        subtitle: 'Deposit log',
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
                const KhataSectionHeader(
                  eyebrow: 'Workspace',
                  title: 'Group Setup',
                ),
                const SizedBox(height: KhataSpace.md),
                KhataLedgerSheet(
                  dividerIndent: 60,
                  children: [
                    _DirectoryRow(
                      title: 'Members',
                      subtitle: 'Roster order & participants',
                      icon: Icons.people_outline,
                      accent: khata.primaryInk,
                      accentBg: khata.primarySoft,
                      onTap: () => Get.to(() => const MembersScreen()),
                    ),
                    _DirectoryRow(
                      title: 'Categories',
                      subtitle: 'Bazaar & kitchen expense tags',
                      icon: Icons.label_outline,
                      accent: khata.expense,
                      accentBg: khata.expenseBg,
                      onTap: () => Get.to(() => const CategoriesScreen()),
                    ),
                    if (canInvite)
                      _DirectoryRow(
                        title: 'Invitations',
                        subtitle: 'Join codes & pending requests',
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
                const KhataSectionHeader(
                  eyebrow: 'Preferences',
                  title: 'Tools & Account',
                ),
                const SizedBox(height: KhataSpace.md),
                KhataLedgerSheet(
                  dividerIndent: 60,
                  children: [
                    _DirectoryRow(
                      title: 'Notice Board',
                      subtitle: 'Announcements & replies',
                      icon: Icons.campaign_outlined,
                      accent: khata.meal,
                      accentBg: khata.mealBg,
                      onTap: () => Get.to(() => const NotesScreen()),
                    ),
                    _DirectoryRow(
                      title: 'Settings',
                      subtitle: 'Account, group & preferences',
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
