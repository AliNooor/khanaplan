import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../app_router.dart';
import '../data/mock_data.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/app_card.dart';
import '../widgets/dialogs.dart';
import '../widgets/pill_button.dart';
import '../widgets/section_label.dart';
import '../widgets/settings_tile.dart';

/// Tab 4: home details, the weekly reminder and data tools.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const _weekDays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

  bool _reminderOn = true;
  String _day = 'Sunday';
  TimeOfDay _time = const TimeOfDay(hour: 19, minute: 0);

  void _openMakePlan() => Navigator.of(context).pushNamed(AppRoutes.makePlan);

  Future<void> _pickDay() async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 0, AppSpacing.screen, AppSpacing.sm),
                child: Text('Reminder day', style: AppText.h2),
              ),
              for (final day in _weekDays)
                ListTile(
                  minTileHeight: 52,
                  contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
                  title: Text(day, style: AppText.body),
                  trailing: day == _day ? const Icon(LucideIcons.check, color: AppColors.primary) : null,
                  onTap: () => Navigator.of(context).pop(day),
                ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ),
        ),
      ),
    );
    if (picked != null) setState(() => _day = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) setState(() => _time = picked);
  }

  /// Visual stand-in for the weekly phone notification (real one comes in A3).
  /// Tapping "Open" goes to Make a plan, like tapping the real notification.
  void _testNotification() {
    showAppSnack(
      context,
      'KhanaPlan: Time to plan next week\'s meals!',
      action: SnackBarAction(label: 'Open', onPressed: _openMakePlan),
    );
  }

  Future<void> _resetSamples() async {
    final ok = await showConfirmDialog(
      context,
      title: 'Reset sample dishes?',
      message: 'The ${MockData.dishes.length} sample dishes come back with their first prices. Your own dishes stay.',
      confirmLabel: 'Reset',
      danger: false,
    );
    if (ok && mounted) showAppSnack(context, 'Sample dishes reset (demo)');
  }

  Future<void> _deleteAll() async {
    final ok = await showConfirmDialog(
      context,
      title: 'Delete all data?',
      message: 'All dishes, plans and settings are removed from this phone. This cannot be undone.',
      confirmLabel: 'Delete all',
    );
    if (ok && mounted) showAppSnack(context, 'All data deleted (demo: nothing is stored yet)');
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 12, AppSpacing.screen, AppSpacing.lg),
        children: [
          Text('Settings', style: AppText.h1),
          const SectionLabel('Home details'),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                SettingsTile(
                  icon: LucideIcons.users,
                  title: 'Family size',
                  value: '${MockData.familySize} people',
                  onTap: _openMakePlan,
                ),
                const Divider(indent: 52),
                SettingsTile(
                  icon: LucideIcons.wallet,
                  title: 'Weekly budget',
                  value: formatRs(MockData.weeklyBudget),
                  onTap: _openMakePlan,
                ),
                const Divider(indent: 52),
                SettingsTile(
                  icon: LucideIcons.target,
                  title: 'Goal',
                  value: 'Keep weight',
                  onTap: _openMakePlan,
                ),
                const Divider(indent: 52),
                SettingsTile(
                  icon: LucideIcons.ban,
                  title: 'Foods to avoid',
                  value: MockData.avoidFoods.join(', '),
                  onTap: _openMakePlan,
                ),
              ],
            ),
          ),
          const SectionLabel('Weekly reminder'),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                SettingsTile(
                  icon: LucideIcons.bellRing,
                  title: 'Remind me to plan',
                  onTap: () => setState(() => _reminderOn = !_reminderOn),
                  trailing: Switch(
                    value: _reminderOn,
                    onChanged: (v) => setState(() => _reminderOn = v),
                  ),
                ),
                const Divider(indent: 52),
                SettingsTile(
                  icon: LucideIcons.calendarDays,
                  title: 'Day',
                  value: _day,
                  enabled: _reminderOn,
                  onTap: _pickDay,
                ),
                const Divider(indent: 52),
                SettingsTile(
                  icon: LucideIcons.clock,
                  title: 'Time',
                  value: _time.format(context),
                  enabled: _reminderOn,
                  onTap: _pickTime,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.md),
                  child: PillButton(
                    label: 'Send test notification',
                    icon: LucideIcons.bell,
                    variant: PillVariant.outline,
                    onPressed: _reminderOn ? _testNotification : null,
                  ),
                ),
              ],
            ),
          ),
          const SectionLabel('Data'),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                SettingsTile(
                  icon: LucideIcons.rotateCcw,
                  title: 'Reset sample dishes',
                  onTap: _resetSamples,
                ),
                const Divider(indent: 52),
                SettingsTile(
                  icon: LucideIcons.trash2,
                  title: 'Delete all data',
                  danger: true,
                  onTap: _deleteAll,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'KhanaPlan 0.2 · Assignment 2 UI with sample data',
            textAlign: TextAlign.center,
            style: AppText.caption,
          ),
        ],
      ),
    );
  }
}
