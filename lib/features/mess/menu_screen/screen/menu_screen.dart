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

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthViewModel>();
    final gutter = KhataConstrainedBody.horizontalGutter(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Menu & More')),
      body: KhataConstrainedBody(
        child: Obx(() {
          final bool canInvite =
              auth.hasPermission(AppPermission.manageInvitations) &&
              auth.hasActiveGroup;
          final groupName = auth.activeGroup.value?.name;
          final roleLabel = auth.roleLabel;

          return ListView(
            padding: EdgeInsets.fromLTRB(
              gutter,
              KhataSpace.sm,
              gutter,
              KhataSpace.xl,
            ),
            children: [
              _MenuSectionCard(
                items: [
                  _MenuRowData(
                    title: 'Members',
                    icon: Icons.people_outline,
                    onTap: () => Get.to(() => const MembersScreen()),
                  ),
                  _MenuRowData(
                    title: 'Categories',
                    icon: Icons.label_outline,
                    onTap: () => Get.to(() => const CategoriesScreen()),
                  ),
                  _MenuRowData(
                    title: 'Meal History',
                    icon: Icons.table_view_outlined,
                    onTap: () => Get.to(() => const MealHistoryReportScreen()),
                  ),
                  _MenuRowData(
                    title: 'Contributions',
                    icon: Icons.history_outlined,
                    onTap: () =>
                        Get.to(() => const ContributionHistoryScreen()),
                  ),
                  _MenuRowData(
                    title: 'Notes',
                    icon: Icons.sticky_note_2_outlined,
                    onTap: () => Get.to(() => const NotesScreen()),
                  ),
                  if (canInvite)
                    _MenuRowData(
                      title: 'Invitations',
                      icon: Icons.vpn_key_outlined,
                      onTap: () => Get.to(
                        () => const InvitationsScreen(),
                        binding: BindingsBuilder(() {
                          Get.lazyPut<InvitationsScreenController>(
                            () => InvitationsScreenController(),
                          );
                        }),
                      ),
                    ),
                  _MenuRowData(
                    title: 'Settings',
                    icon: Icons.settings_outlined,
                    trailing: KhataBadge(
                      label: roleLabel,
                      tone: auth.isManager
                          ? KhataBadgeTone.primary
                          : KhataBadgeTone.neutral,
                    ),
                    onTap: () => Get.to(() => const SettingsScreen()),
                  ),
                ],
              ),
              if (groupName != null && groupName.isNotEmpty) ...[
                const SizedBox(height: KhataSpace.md),
                KhataCard(
                  color: context.khata.muted,
                  elevated: false,
                  padding: const EdgeInsets.symmetric(
                    horizontal: KhataSpace.lg,
                    vertical: KhataSpace.md,
                  ),
                  child: Row(
                    children: [
                      ExcludeSemantics(
                        child: Icon(
                          Icons.groups_outlined,
                          size: 20,
                          color: context.khata.primaryInk,
                        ),
                      ),
                      const SizedBox(width: KhataSpace.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Active Mess Group',
                              style: context.khataText.labelSmall,
                            ),
                            Text(
                              groupName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.khataText.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          );
        }),
      ),
    );
  }
}

class _MenuRowData {
  final String title;
  final IconData icon;
  final VoidCallback onTap;
  final Widget? trailing;

  const _MenuRowData({
    required this.title,
    required this.icon,
    required this.onTap,
    this.trailing,
  });
}

class _MenuSectionCard extends StatelessWidget {
  final List<_MenuRowData> items;

  const _MenuSectionCard({required this.items});

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final textTheme = context.khataText;

    return KhataCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            InkWell(
              onTap: items[i].onTap,
              splashColor: khata.primary.withValues(alpha: 0.08),
              highlightColor: khata.primary.withValues(alpha: 0.04),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 54),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: KhataSpace.lg,
                    vertical: KhataSpace.sm,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: khata.primarySoft,
                          borderRadius: BorderRadius.circular(
                            KhataRadius.control,
                          ),
                        ),
                        child: ExcludeSemantics(
                          child: Icon(
                            items[i].icon,
                            size: 19,
                            color: khata.primaryInk,
                          ),
                        ),
                      ),
                      const SizedBox(width: KhataSpace.md),
                      Expanded(
                        child: Text(
                          items[i].title,
                          style: textTheme.titleMedium,
                        ),
                      ),
                      if (items[i].trailing != null) ...[
                        items[i].trailing!,
                        const SizedBox(width: KhataSpace.sm),
                      ],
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
            ),
            if (i < items.length - 1)
              Divider(
                color: khata.border,
                height: 1,
                indent: 62,
                endIndent: KhataSpace.lg,
              ),
          ],
        ],
      ),
    );
  }
}
