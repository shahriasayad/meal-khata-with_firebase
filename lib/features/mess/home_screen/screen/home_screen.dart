import 'package:flutter/material.dart';
import 'package:get/get.dart';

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

    return Scaffold(
      body: Obx(
        () => IndexedStack(
          index: controller.currentTabIndex.value,
          children: _screens,
        ),
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: khata.border)),
        ),
        child: Obx(
          () => NavigationBar(
            selectedIndex: controller.currentTabIndex.value,
            onDestinationSelected: controller.setTabIndex,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.dashboard_outlined),
                selectedIcon: Icon(Icons.dashboard),
                label: 'Dashboard',
              ),
              NavigationDestination(
                icon: Icon(Icons.restaurant_outlined),
                selectedIcon: Icon(Icons.restaurant),
                label: 'Meals',
              ),
              NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined),
                selectedIcon: Icon(Icons.receipt_long),
                label: 'Expenses',
              ),
              NavigationDestination(
                icon: Icon(Icons.grid_view_outlined),
                selectedIcon: Icon(Icons.grid_view_rounded),
                label: 'Menu',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
