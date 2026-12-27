import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../app_router.dart';
import '../models/home_settings.dart';
import '../models/plan.dart';
import '../services/reminder_service.dart';
import '../state/app_state.dart';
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
  AppState get _state => context.read<AppState>();
  void _openMakePlan() => Navigator.of(context).pushNamed(AppRoutes.makePlan);

  Future<void> _pickDay() async {
    final current = _state.settings.reminderDay;
    final picked = await showModalBottomSheet<int>(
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
              for (var day = 1; day <= 7; day++)
                ListTile(
                  minTileHeight: 52,
                  contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
                  title: Text(weekDayNames[day - 1], style: AppText.body),
                  trailing: day == current ? const Icon(LucideIcons.check, color: AppColors.primary) : null,
                  onTap: () => Navigator.of(context).pop(day),
                ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ),
        ),
      ),
    );
    if (picked != null) await _run(() => _state.setReminderTime(day: picked));
  }

  Future<void> _pickTime() async {
    final s = _state.settings;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: s.reminderHour, minute: s.reminderMinute),
    );
    if (picked != null) await _run(() => _state.setReminderTime(hour: picked.hour, minute: picked.minute));
  }

  String _nextReminder(HomeSettings s) {
    final next = nextReminder(DateTime.now(), weekday: s.reminderDay, hour: s.reminderHour, minute: s.reminderMinute);
    return '${weekDayNames[next.weekday - 1]} ${formatDay(next)}, ${TimeOfDay.fromDateTime(next).format(context)}';
  }

  Future<void> _toggleReminder(bool on) => _run(() => _state.setReminder(on: on));

  Future<void> _testNotification() => _run(_state.sendTestNotification);

  /// Runs a reminder action and explains the problem when it did not work.
  Future<void> _run(Future<ReminderResult> Function() action) async {
    var result = ReminderResult.ok;
    await tryAction(context, () async => result = await action());
    if (!mounted) return;
    switch (result) {
      case ReminderResult.ok:
        break;
      case ReminderResult.denied:
        await showInfoDialog(
          context,
          title: 'Notifications are blocked',
          message: 'KhanaPlan cannot remind you until you allow notifications in your phone or browser settings. '
              'Everything else in the app still works.',
        );
      case ReminderResult.unavailable:
        await showInfoDialog(
          context,
          title: 'Reminders do not work here',
          message: 'This device or browser cannot show notifications. Everything else in the app still works.',
        );
    }
  }

  Future<void> _resetSamples() async {
    final ok = await showConfirmDialog(
      context,
      title: 'Reset sample dishes?',
      message: 'The 30 sample dishes come back with their first prices. Your own dishes stay.',
      confirmLabel: 'Reset',
      danger: false,
    );
    if (!ok || !mounted) return;
    if (await tryAction(context, _state.loadSampleDishes) && mounted) showAppSnack(context, 'Sample dishes reset');
  }

  Future<void> _deleteAll() async {
    final ok = await showConfirmDialog(
      context,
      title: 'Delete all data?',
      message: 'All dishes, plans and settings are removed from this phone. This cannot be undone.',
      confirmLabel: 'Delete all',
    );
    if (!ok || !mounted) return;
    if (await tryAction(context, _state.deleteAllData) && mounted) showAppSnack(context, 'All data deleted');
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppState>().settings;
    final reminderOn = settings.reminderOn;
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
                  value: '${settings.familySize} ${settings.familySize == 1 ? 'person' : 'people'}',
                  onTap: _openMakePlan,
                ),
                const Divider(indent: 52),
                SettingsTile(
                  icon: LucideIcons.wallet,
                  title: 'Weekly budget',
                  value: formatRs(settings.weeklyBudget),
                  onTap: _openMakePlan,
                ),
                const Divider(indent: 52),
                SettingsTile(
                  icon: LucideIcons.target,
                  title: 'Goal',
                  value: '${settings.goal.label} weight',
                  onTap: _openMakePlan,
                ),
                const Divider(indent: 52),
                SettingsTile(
                  icon: LucideIcons.ban,
                  title: 'Foods to avoid',
                  value: settings.avoidFoods.isEmpty ? 'None' : settings.avoidFoods.join(', '),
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
                  onTap: () => _toggleReminder(!reminderOn),
                  trailing: Switch(
                    value: reminderOn,
                    onChanged: _toggleReminder,
                  ),
                ),
                const Divider(indent: 52),
                SettingsTile(
                  icon: LucideIcons.calendarDays,
                  title: 'Day',
                  value: weekDayNames[settings.reminderDay - 1],
                  enabled: reminderOn,
                  onTap: _pickDay,
                ),
                const Divider(indent: 52),
                SettingsTile(
                  icon: LucideIcons.clock,
                  title: 'Time',
                  value: TimeOfDay(hour: settings.reminderHour, minute: settings.reminderMinute).format(context),
                  enabled: reminderOn,
                  onTap: _pickTime,
                ),
                if (reminderOn)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.sm),
                    child: Text('Next reminder: ${_nextReminder(settings)}', style: AppText.caption),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.md),
                  child: PillButton(
                    label: 'Send test notification',
                    icon: LucideIcons.bell,
                    variant: PillVariant.outline,
                    onPressed: _testNotification,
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
            'KhanaPlan 1.0 · Your data stays on this device',
            textAlign: TextAlign.center,
            style: AppText.caption,
          ),
        ],
      ),
    );
  }
}
