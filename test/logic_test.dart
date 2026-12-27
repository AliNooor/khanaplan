import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:khanaplan/data/sample_dishes.dart';
import 'package:khanaplan/models/dish.dart';
import 'package:khanaplan/models/home_settings.dart';
import 'package:khanaplan/models/plan.dart';
import 'package:khanaplan/services/planner.dart';
import 'package:khanaplan/services/reminder_service.dart';
import 'package:khanaplan/services/shopping_builder.dart';
import 'package:khanaplan/utils/format.dart';
import 'package:khanaplan/utils/validators.dart';

final _dishes = [
  for (final (i, d) in sampleDishes.indexed)
    Dish(
      id: i + 1, name: d.name, side: d.side, mealType: d.mealType, price: d.price, calories: d.calories, //
      protein: d.protein, vegetarian: d.vegetarian, ingredients: d.ingredients,
    ),
];

int _cost(PlanReady plan) => plan.days.expand((d) => d.values).fold(0, (sum, d) => sum + d.price);

void main() {
  group('planner (FR-07)', () {
    test('50 random plans all keep the rules', () {
      const settings = HomeSettings(weeklyBudget: 6000, avoidFoods: ['Beef', 'Fish']);
      for (var seed = 0; seed < 50; seed++) {
        final plan = buildPlan(_dishes, settings, random: Random(seed)) as PlanReady;
        expect(plan.days.length, 7);
        expect(_cost(plan) * settings.familySize, lessThanOrEqualTo(6000));
        final uses = <int, int>{};
        for (final day in plan.days) {
          day.forEach((type, dish) {
            expect(dish.mealType, type);
            expect(dish.containsAny(settings.avoidFoods), isFalse);
            uses.update(dish.id!, (n) => n + 1, ifAbsent: () => 1);
          });
        }
        expect(uses.values.reduce(max), lessThanOrEqualTo(2));
      }
    });

    test('too low budget reports the lowest budget, and that budget works', () {
      final result = buildPlan(_dishes, const HomeSettings(weeklyBudget: 1000)) as BudgetTooLow;
      expect(buildPlan(_dishes, HomeSettings(weeklyBudget: result.lowestBudget)), isA<PlanReady>());
      expect(buildPlan(_dishes, HomeSettings(weeklyBudget: result.lowestBudget - 1)), isA<BudgetTooLow>());
    });

    test('reports which meal has too few dishes', () {
      final few = _dishes.where((d) => d.mealType != MealType.breakfast).toList();
      final result = buildPlan(few, const HomeSettings()) as NotEnoughDishes;
      expect((result.type, result.have, result.need), (MealType.breakfast, 0, 4));
    });

    test('a higher goal gives more calories', () {
      double average(Goal goal) {
        final plan = buildPlan(_dishes, HomeSettings(weeklyBudget: 20000, goal: goal), random: Random(1)) as PlanReady;
        return plan.days.expand((d) => d.values).fold(0, (sum, d) => sum + d.calories) / 7;
      }

      expect(average(Goal.lose), closeTo(1700, 60));
      expect(average(Goal.gain), greaterThan(average(Goal.keep)));
    });

    test('a plan from 30 dishes takes less than 3 seconds, 10 runs (NFR-03)', () {
      var slowest = 0;
      for (var run = 0; run < 10; run++) {
        final watch = Stopwatch()..start();
        buildPlan(_dishes, const HomeSettings());
        slowest = max(slowest, watch.elapsedMilliseconds);
      }
      // ignore: avoid_print
      print('Slowest plan: $slowest ms');
      expect(slowest, lessThan(3000));
    });

    test('Saturday and Sunday plan the next week', () {
      expect(planWeekStart(DateTime(2026, 12, 16)), DateTime(2026, 12, 14));
      expect(planWeekStart(DateTime(2026, 12, 18)), DateTime(2026, 12, 14));
      expect(planWeekStart(DateTime(2026, 12, 19)), DateTime(2026, 12, 21));
      expect(planWeekStart(DateTime(2026, 12, 20)), DateTime(2026, 12, 21));
    });
  });

  test('foods to avoid match whole words', () {
    final chana = _dishes.firstWhere((d) => d.name == 'Chana');
    expect(chana.containsAny(['Chicken']), isFalse);
    expect(chana.containsAny(['chickpea']), isTrue);
    expect(_dishes.firstWhere((d) => d.name == 'Omelette').containsAny(['Egg']), isTrue);
  });

  test('next reminder is always in the future, on the right day', () {
    final tuesday = DateTime(2026, 12, 15, 19, 0);
    expect(nextReminder(tuesday, weekday: 7, hour: 19, minute: 0), DateTime(2026, 12, 20, 19));
    expect(nextReminder(tuesday, weekday: 2, hour: 19, minute: 1), DateTime(2026, 12, 15, 19, 1));
    expect(nextReminder(tuesday, weekday: 2, hour: 19, minute: 0), DateTime(2026, 12, 22, 19));
    expect(nextReminder(tuesday, weekday: 1, hour: 8, minute: 0), DateTime(2026, 12, 21, 8));
  });

  test('shopping list adds up amounts for the family', () {
    Dish dish(String name, List<Ingredient> items) => Dish(
          name: name, mealType: MealType.lunch, price: 1, calories: 1, protein: 1, vegetarian: true, //
          ingredients: items,
        );
    final plan = WeekPlan(id: 1, weekStart: DateTime(2026, 12, 14), days: [
      DayPlan(date: DateTime(2026, 12, 14), meals: {
        MealType.lunch: dish('A', const [Ingredient('Rice', '150 g'), Ingredient('Onion', '1/2'), Ingredient('Salt')]),
      }),
      DayPlan(date: DateTime(2026, 12, 15), meals: {
        MealType.lunch:
            dish('B', const [Ingredient('rice', '0.2 kg'), Ingredient('Onion', '1'), Ingredient('Milk', '1 cup')]),
      }),
    ]);
    final items = {
      for (final g in buildShoppingList(plan, 4, {'rice'}))
        for (final i in g.items) i.name: i,
    };
    expect(items['Rice']!.quantity, '1.4 kg');
    expect(items['Rice']!.bought, isTrue);
    expect(items['Onion']!.quantity, '660 g', reason: '6 onions of 110 g');
    expect(items['Salt']!.quantity, 'as needed');
    expect(items['Milk']!.quantity, '960 ml');
  });

  test('ingredient text is split into name and amount', () {
    expect(Ingredient.parse('Chana daal 100 g').amount, '100 g');
    expect(Ingredient.parse(' Chana  daal 100 g').name, 'Chana daal');
    expect(Ingredient.parse('Salt').amount, '');
  });

  test('form checks', () {
    expect(Validators.dishName('  '), 'Dish name cannot be empty');
    expect(Validators.dishName('12345'), isNotNull);
    expect(Validators.dishName('Daal'), isNull);
    expect(Validators.price('0'), 'Must be more than 0');
    expect(Validators.price('5001'), 'Must be 5,000 or less');
    expect(Validators.price('abc'), 'Enter a number');
    expect(Validators.protein('0'), isNull);
    expect(Validators.budget('999'), 'Budget must be at least Rs 1,000');
    expect(Validators.budget('7500'), isNull);
  });

  test('a plan is over from the next Monday', () {
    final plan = WeekPlan(id: 1, weekStart: DateTime(2026, 12, 28), days: const []);
    expect(plan.isOver(DateTime(2027, 1, 3, 23, 59)), isFalse, reason: 'Sunday is still in the week');
    expect(plan.isOver(DateTime(2027, 1, 4)), isTrue);
    expect(plan.isOver(DateTime(2026, 12, 27)), isFalse, reason: 'the week has not started');
  });

  test('rupees and week labels', () {
    expect(formatRs(125000), 'Rs 125,000');
    expect(formatWeek(DateTime(2026, 12, 14)), '14–20 Dec');
    expect(formatWeek(DateTime(2026, 12, 28)), '28 Dec–3 Jan');
  });
}
