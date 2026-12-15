import 'dart:math';

import '../models/dish.dart';
import '../models/home_settings.dart';

sealed class PlanResult {
  const PlanResult();
}

/// 7 days with breakfast, lunch and dinner.
class PlanReady extends PlanResult {
  const PlanReady(this.days);
  final List<Map<MealType, Dish>> days;
}

/// Too few dishes of one meal type (after foods to avoid are removed).
class NotEnoughDishes extends PlanResult {
  const NotEnoughDishes(this.type, {required this.have, required this.need});
  final MealType type;
  final int have;
  final int need;
}

/// Even the cheapest week costs more than the budget.
class BudgetTooLow extends PlanResult {
  const BudgetTooLow(this.lowestBudget);
  final int lowestBudget;
}

/// Builds the week plan (FR-07). Rules that are never broken:
///  - total price x family size is inside the weekly budget
///  - no dish is used more than [HomeSettings.maxUses] times
///  - no dish has a food to avoid
/// Inside those rules it looks for days close to the calorie goal, with variety.
///
/// How: start with the cheapest valid week, then try many small random changes
/// and keep the ones that make the score better (simulated annealing).
PlanResult buildPlan(List<Dish> dishes, HomeSettings settings, {Random? random}) {
  const days = 7;
  final rng = random ?? Random();
  final maxUses = settings.maxUses;
  final need = (days / maxUses).ceil();

  final allowed = dishes.where((d) => !d.containsAny(settings.avoidFoods)).toList();
  final options = <List<Dish>>[];
  for (final type in MealType.values) {
    final list = allowed.where((d) => d.mealType == type).toList()..sort((a, b) => a.price.compareTo(b.price));
    if (list.length < need) return NotEnoughDishes(type, have: list.length, need: need);
    options.add(list);
  }

  // week[type][day], cheapest dishes first, each used up to maxUses times.
  final week = [
    for (final list in options) [for (var day = 0; day < days; day++) list[day ~/ maxUses]],
  ];
  int cost() => week.fold(0, (sum, row) => sum + row.fold(0, (s, d) => s + d.price));
  var total = cost();
  if (total * settings.familySize > settings.weeklyBudget) {
    return BudgetTooLow(total * settings.familySize);
  }

  final goal = settings.goal.calories;
  double score() {
    var points = 0.0;
    for (var day = 0; day < days; day++) {
      final off = (week[0][day].calories + week[1][day].calories + week[2][day].calories - goal) / goal;
      points += off * off * 100;
    }
    for (final row in week) {
      for (var a = 0; a < days; a++) {
        for (var b = a + 1; b < days; b++) {
          if (row[a].id != row[b].id) continue;
          points += b - a <= 1 ? 4 : 0.6; // the same dish 2 days in a row is boring
        }
      }
    }
    return points;
  }

  var current = score();
  var best = current;
  var bestWeek = [
    for (final row in week) [...row]
  ];
  const steps = 12000;
  for (var step = 0; step < steps; step++) {
    final heat = 2.0 * (1 - step / steps) + 0.01;
    final row = week[rng.nextInt(week.length)];
    final list = options[week.indexOf(row)];
    final a = rng.nextInt(days);
    final oldA = row[a];

    if (rng.nextInt(3) == 0) {
      // Move: two days trade this meal. The price stays the same.
      final b = rng.nextInt(days);
      row[a] = row[b];
      row[b] = oldA;
      final next = score();
      if (next <= current || rng.nextDouble() < exp((current - next) / heat)) {
        current = next;
      } else {
        row[b] = row[a];
        row[a] = oldA;
      }
    } else {
      // Change: use another dish for this meal.
      final dish = list[rng.nextInt(list.length)];
      if (dish.id == oldA.id || row.where((d) => d.id == dish.id).length >= maxUses) continue;
      final newTotal = total - oldA.price + dish.price;
      if (newTotal * settings.familySize > settings.weeklyBudget) continue;
      row[a] = dish;
      final next = score();
      if (next <= current || rng.nextDouble() < exp((current - next) / heat)) {
        current = next;
        total = newTotal;
      } else {
        row[a] = oldA;
      }
    }
    if (current < best) {
      best = current;
      bestWeek = [
        for (final r in week) [...r]
      ];
    }
  }

  return PlanReady([
    for (var day = 0; day < days; day++) {for (final type in MealType.values) type: bestWeek[type.index][day]},
  ]);
}

/// Monday of the week to plan. On Saturday and Sunday the next week is
/// planned, because this week is almost over.
DateTime planWeekStart(DateTime today) {
  final monday = DateTime(today.year, today.month, today.day - (today.weekday - 1));
  return today.weekday >= DateTime.saturday ? DateTime(monday.year, monday.month, monday.day + 7) : monday;
}
