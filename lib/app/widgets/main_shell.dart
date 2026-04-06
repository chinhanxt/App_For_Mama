import 'package:flutter/material.dart';

import '../../core/state/app_controller.dart';
import '../../core/state/app_scope.dart';
import '../../features/auth/sign_in_screen.dart';
import '../../features/auth/unlock_screen.dart';
import '../../features/entry/daily_entry_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/menu/menu_screen.dart';
import '../../features/reports/reports_screen.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);

    if (controller.isInitializing) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (controller.currentUser == null) {
      return const SignInScreen();
    }

    if (!controller.isUnlocked) {
      return const UnlockScreen();
    }

    final screens = [
      const HomeScreen(),
      const DailyEntryScreen(),
      const ReportsScreen(),
      const MenuScreen(),
    ];

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: screens[controller.currentTab.index],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: controller.currentTab.index,
        onDestinationSelected: (index) {
          controller.setTab(AppTab.values[index]);
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_rounded), label: 'Nhà'),
          NavigationDestination(
            icon: Icon(Icons.restaurant_menu_rounded),
            label: 'Hôm nay',
          ),
          NavigationDestination(
            icon: Icon(Icons.insert_chart_rounded),
            label: 'Báo cáo',
          ),
          NavigationDestination(icon: Icon(Icons.tapas_rounded), label: 'Món'),
        ],
      ),
    );
  }
}
