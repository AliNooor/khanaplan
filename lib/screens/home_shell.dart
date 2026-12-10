import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'dishes_screen.dart';
import 'settings_screen.dart';
import 'shopping_screen.dart';
import 'week_screen.dart';

/// The 4 main places on a bottom tab bar. Each tab keeps its state
/// (IndexedStack). Android back on another tab returns to Week first.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  static const _weekTab = 0;
  static const _settingsTab = 3;

  int _index = _weekTab;

  void _select(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _index == _weekTab,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _select(_weekTab);
      },
      child: Scaffold(
        body: IndexedStack(
          index: _index,
          children: [
            WeekScreen(onOpenReminder: () => _select(_settingsTab)),
            const DishesScreen(),
            const ShoppingScreen(),
            const SettingsScreen(),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: _select,
          destinations: const [
            NavigationDestination(icon: Icon(LucideIcons.calendarDays), label: 'Week'),
            NavigationDestination(icon: Icon(LucideIcons.utensils), label: 'Dishes'),
            NavigationDestination(icon: Icon(LucideIcons.shoppingBasket), label: 'Shopping'),
            NavigationDestination(icon: Icon(LucideIcons.settings), label: 'Settings'),
          ],
        ),
      ),
    );
  }
}
