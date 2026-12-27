import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import 'dishes_screen.dart';
import 'settings_screen.dart';
import 'shopping_screen.dart';
import 'week_screen.dart';

/// The 4 main places on a bottom tab bar. Each tab keeps its state
/// (IndexedStack). Android back on another tab returns to Week first.
class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  static const _weekTab = 0;
  static const _settingsTab = 3;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    if (state.loading) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: AppSpacing.md),
              Text('Opening your dishes', style: AppText.caption),
            ],
          ),
        ),
      );
    }
    if (state.failed) {
      return Scaffold(
        body: EmptyState(
          icon: LucideIcons.databaseZap,
          title: 'Could not open your data',
          message: 'Your dishes are stored on this device, but the file could not be opened.',
          actionLabel: 'Try again',
          onAction: state.load,
        ),
      );
    }

    return ValueListenableBuilder<int>(
      valueListenable: state.tab,
      builder: (context, index, _) => PopScope(
        canPop: index == _weekTab,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) state.tab.value = _weekTab;
        },
        child: Scaffold(
          body: IndexedStack(
            index: index,
            children: [
              WeekScreen(onOpenReminder: () => state.tab.value = _settingsTab),
              const DishesScreen(),
              const ShoppingScreen(),
              const SettingsScreen(),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: index,
            onDestinationSelected: (i) => state.tab.value = i,
            destinations: const [
              NavigationDestination(icon: Icon(LucideIcons.calendarDays), label: 'Week'),
              NavigationDestination(icon: Icon(LucideIcons.utensils), label: 'Dishes'),
              NavigationDestination(icon: Icon(LucideIcons.shoppingBasket), label: 'Shopping'),
              NavigationDestination(icon: Icon(LucideIcons.settings), label: 'Settings'),
            ],
          ),
        ),
      ),
    );
  }
}
