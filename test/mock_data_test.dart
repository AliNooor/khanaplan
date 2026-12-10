import 'package:flutter_test/flutter_test.dart';
import 'package:khanaplan/data/mock_data.dart';
import 'package:khanaplan/models/dish.dart';
import 'package:khanaplan/utils/format.dart';

void main() {
  test('rupee format groups thousands', () {
    expect(formatRs(7500), 'Rs 7,500');
    expect(formatRs(60), 'Rs 60');
    expect(formatRs(125000), 'Rs 125,000');
  });

  test('sample plan has 21 meals in the right order', () {
    final plan = MockData.weekPlan();
    expect(plan.length, 7);
    for (final day in plan) {
      expect(day.meals.map((m) => m.mealType).toList(),
          [MealType.breakfast, MealType.lunch, MealType.dinner]);
    }
  });

  test('sample plan uses no dish more than 2 times', () {
    final counts = <String, int>{};
    for (final meal in MockData.weekPlan().expand((d) => d.meals)) {
      counts[meal.id] = (counts[meal.id] ?? 0) + 1;
    }
    expect(counts.values.every((c) => c <= 2), isTrue);
  });

  test('sample plan stays inside the weekly budget', () {
    expect(MockData.planTotal(MockData.weekPlan()), lessThanOrEqualTo(MockData.weeklyBudget));
  });
}
