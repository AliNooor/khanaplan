import 'package:sqflite/sqflite.dart';

import '../models/dish.dart';
import '../models/plan.dart';

/// Saves the week plan and the shopping list ticks.
class PlanRepository {
  const PlanRepository(this._db);

  final Database _db;

  /// The saved plan, or null when there is none yet.
  Future<WeekPlan?> load(List<Dish> dishes) async {
    final plans = await _db.query('plans', orderBy: 'id DESC', limit: 1);
    if (plans.isEmpty) return null;
    final id = plans.first['id'] as int;
    final start = DateTime.parse(plans.first['week_start'] as String);
    final byId = {for (final d in dishes) d.id: d};
    final meals = {
      for (final row in await _db.query('plan_meals', where: 'plan_id = ?', whereArgs: [id]))
        (row['day'] as int, row['meal_type'] as String): byId[row['dish_id']],
    };
    return WeekPlan(
      id: id,
      weekStart: start,
      days: [
        for (var day = 0; day < 7; day++)
          DayPlan(
            date: DateTime(start.year, start.month, start.day + day),
            meals: {for (final type in MealType.values) type: meals[(day, type.name)]},
          ),
      ],
    );
  }

  /// Saves a new plan and removes the old one.
  Future<void> replace(DateTime weekStart, List<Map<MealType, Dish>> days) => _db.transaction((txn) async {
        await txn.delete('plans');
        final id = await txn.insert('plans', {'week_start': weekStart.toIso8601String().substring(0, 10)});
        final batch = txn.batch();
        for (var day = 0; day < days.length; day++) {
          days[day].forEach((type, dish) {
            batch.insert('plan_meals', {'plan_id': id, 'day': day, 'meal_type': type.name, 'dish_id': dish.id});
          });
        }
        await batch.commit(noResult: true);
      });

  Future<void> setMeal(int planId, int day, MealType type, int dishId) => _db.insert(
        'plan_meals',
        {'plan_id': planId, 'day': day, 'meal_type': type.name, 'dish_id': dishId},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

  Future<void> deleteAll() => _db.delete('plans');

  Future<Set<String>> loadTicks(int planId) async {
    final rows = await _db.query('shopping_ticks', where: 'plan_id = ?', whereArgs: [planId]);
    return {for (final row in rows) row['item'] as String};
  }

  Future<void> setTick(int planId, String item, {required bool bought}) => bought
      ? _db.insert('shopping_ticks', {'plan_id': planId, 'item': item}, conflictAlgorithm: ConflictAlgorithm.ignore)
      : _db.delete('shopping_ticks', where: 'plan_id = ? AND item = ?', whereArgs: [planId, item]);

  Future<void> clearTicks(int planId) => _db.delete('shopping_ticks', where: 'plan_id = ?', whereArgs: [planId]);
}
