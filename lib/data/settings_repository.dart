import 'package:sqflite/sqflite.dart';

import '../models/home_settings.dart';

/// Saves home details, foods to avoid and the reminder choices.
class SettingsRepository {
  const SettingsRepository(this._db);

  final Database _db;

  Future<HomeSettings> load() async {
    final rows = await _db.query('settings');
    if (rows.isEmpty) return const HomeSettings();
    final row = rows.first;
    final foods = await _db.query('avoid_foods', orderBy: 'name');
    return HomeSettings(
      weeklyBudget: row['weekly_budget'] as int,
      familySize: row['family_size'] as int,
      goal: Goal.values.byName(row['goal'] as String),
      maxTwice: row['max_twice'] == 1,
      avoidFoods: [for (final f in foods) f['name'] as String],
      reminderOn: row['reminder_on'] == 1,
      reminderDay: row['reminder_day'] as int,
      reminderHour: row['reminder_hour'] as int,
      reminderMinute: row['reminder_minute'] as int,
    );
  }

  Future<void> save(HomeSettings s) => _db.transaction((txn) async {
        await txn.insert(
          'settings',
          {
            'id': 1,
            'weekly_budget': s.weeklyBudget,
            'family_size': s.familySize,
            'goal': s.goal.name,
            'max_twice': s.maxTwice ? 1 : 0,
            'reminder_on': s.reminderOn ? 1 : 0,
            'reminder_day': s.reminderDay,
            'reminder_hour': s.reminderHour,
            'reminder_minute': s.reminderMinute,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
        await txn.delete('avoid_foods');
        for (final food in s.avoidFoods) {
          await txn.insert('avoid_foods', {'name': food}, conflictAlgorithm: ConflictAlgorithm.ignore);
        }
      });
}
