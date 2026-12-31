import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/khata_colors.dart';
import '../../dashboard_screen/screen/dashboard_screen.dart';
import '../../expense_screen/screen/expense_screen.dart';
import '../../meal_entry_screen/screen/meal_entry_screen.dart';
import '../../menu_screen/screen/menu_screen.dart';
import '../controller/home_screen_controller.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const List<Widget> _screens = [
    DashboardScreen(),
    MealEntryScreen(),
    ExpenseScreen(),
    MenuScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final controller = HomeScreenController.instance;
    final khata = context.khata;
    final l10n = context.l10n;
    final width = MediaQuery.sizeOf(context).width;
    final bool useRail = width >= KhataSpace.railBreakpoint;

    if (useRail) {
      return Scaffold(
        body: Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: khata.card,
                border: Border(right: BorderSide(color: khata.border)),
              ),
              child: SafeArea(
                child: Obx(
                  () => NavigationRail(
                    selectedIndex: controller.currentTabIndex.value,
                    onDestinationSelected: controller.setTabIndex,
                    labelType: NavigationRailLabelType.all,
                    leading: Padding(
                      padding: const EdgeInsets.only(
                        top: KhataSpace.sm,
                        bottom: KhataSpace.lg,
                      ),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: khata.primary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ExcludeSemantics(
                          child: Icon(
                            Icons.menu_book_rounded,
                            size: 20,
                            color: khata.onPrimary,
                          ),
                        ),
                      ),
                    ),
                    destinations: [
                      NavigationRailDestination(
                        icon: const Icon(Icons.space_dashboard_outlined),
                        selectedIcon: const Icon(Icons.space_dashboard_rounded),
                        label: Text(l10n.navDashboard),
                      ),
                      NavigationRailDestination(
                        icon: const Icon(Icons.restaurant_menu_outlined),
                        selectedIcon: const Icon(Icons.restaurant_menu_rounded),
                        label: Text(l10n.navMeals),
                      ),
                      NavigationRailDestination(
                        icon: const Icon(Icons.swap_vert_circle_outlined),
                        selectedIcon: const Icon(
                          Icons.swap_vert_circle_rounded,
                        ),
                        label: Text(l10n.navExpenses),
                      ),
                      NavigationRailDestination(
                        icon: const Icon(Icons.widgets_outlined),
                        selectedIcon: const Icon(Icons.widgets_rounded),
                        label: Text(l10n.navMenu),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: Obx(
                () => IndexedStack(
                  index: controller.currentTabIndex.value,
                  children: _screens,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: Obx(
        () => IndexedStack(
          index: controller.currentTabIndex.value,
          children: _screens,
        ),
      ),
      bottomNavigationBar: Obx(
        () => _KhataBottomDock(
          selectedIndex: controller.currentTabIndex.value,
          onSelect: controller.setTabIndex,
        ),
      ),
    );
  }
}

class _KhataBottomDock extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  const _KhataBottomDock({
    required this.selectedIndex,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final l10n = context.l10n;

    final items = [
      (
        label: l10n.navDashboard,
        icon: Icons.space_dashboard_outlined,
        activeIcon: Icons.space_dashboard_rounded,
        activeColor: khata.primaryInk,
        activeBg: khata.primarySoft,
      ),
      (
        label: l10n.navMeals,
        icon: Icons.restaurant_menu_outlined,
        activeIcon: Icons.restaurant_menu_rounded,
        activeColor: khata.meal,
        activeBg: khata.mealBg,
      ),
      (
        label: l10n.navExpenses,
        icon: Icons.swap_vert_circle_outlined,
        activeIcon: Icons.swap_vert_circle_rounded,
        activeColor: khata.expense,
        activeBg: khata.expenseBg,
      ),
      (
        label: l10n.navMenu,
        icon: Icons.widgets_outlined,
        activeIcon: Icons.widgets_rounded,
        activeColor: khata.primaryInk,
        activeBg: khata.primarySoft,
      ),
    ];

    return DecoratedBox(
      decoration: BoxDecoration(
        color: khata.card,
        border: Border(top: BorderSide(color: khata.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: KhataSpace.sm,
            vertical: 6,
          ),
          child: Row(
            children: [
              for (int i = 0; i < items.length; i++)
                Expanded(
                  child: _DockItem(
                    label: items[i].label,
                    icon: items[i].icon,
                    activeIcon: items[i].activeIcon,
                    selected: selectedIndex == i,
                    activeColor: items[i].activeColor,
                    activeBg: items[i].activeBg,
                    onTap: () => onSelect(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DockItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final bool selected;
  final Color activeColor;
  final Color activeBg;
  final VoidCallback onTap;

  const _DockItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.selected,
    required this.activeColor,
    required this.activeBg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: KhataSpace.minTouchTarget,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedContainer(
                  duration: reduceMotion ? Duration.zero : KhataMotion.fast,
                  curve: KhataMotion.ease,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: selected ? activeBg : Colors.transparent,
                    borderRadius: BorderRadius.circular(KhataRadius.pill),
                  ),
                  child: Icon(
                    selected ? activeIcon : icon,
                    size: 22,
                    color: selected ? activeColor : khata.mutedForeground,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.khataText.labelSmall?.copyWith(
                    fontSize: 11,
                    letterSpacing: 0,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected ? activeColor : khata.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
