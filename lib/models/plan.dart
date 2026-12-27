import 'dish.dart';

const weekDayNames = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

/// One day of the plan. A meal is null when its dish was deleted.
class DayPlan {
  const DayPlan({required this.date, required this.meals});

  final DateTime date;
  final Map<MealType, Dish?> meals;

  String get name => weekDayNames[date.weekday - 1];
  String get letter => name[0];
  Iterable<Dish> get dishes => meals.values.whereType<Dish>();

  int get calories => dishes.fold(0, (sum, d) => sum + d.calories);
  int get protein => dishes.fold(0, (sum, d) => sum + d.protein);
  int get pricePerPerson => dishes.fold(0, (sum, d) => sum + d.price);
}

/// The saved 7-day plan, Monday to Sunday.
class WeekPlan {
  const WeekPlan({required this.id, required this.weekStart, required this.days});

  final int id;
  final DateTime weekStart;
  final List<DayPlan> days;

  int get mealCount => days.fold(0, (sum, d) => sum + d.dishes.length);
  int get pricePerPerson => days.fold(0, (sum, d) => sum + d.pricePerPerson);
  int get averageCalories => (days.fold(0, (sum, d) => sum + d.calories) / days.length).round();

  /// True from the Monday after the planned week.
  bool isOver(DateTime today) => !DateTime(today.year, today.month, today.day)
      .isBefore(DateTime(weekStart.year, weekStart.month, weekStart.day + 7));

  int timesUsed(int? dishId) => days.fold(0, (sum, d) => sum + d.dishes.where((m) => m.id == dishId).length);

  /// For example: ["Monday dinner", "Thursday dinner"].
  List<String> wherePlanned(int? dishId) => [
        for (final day in days)
          for (final entry in day.meals.entries)
            if (entry.value != null && entry.value!.id == dishId) '${day.name} ${entry.key.label.toLowerCase()}',
      ];
}

class ShoppingItem {
  const ShoppingItem(this.name, this.quantity, {this.bought = false});

  final String name;
  final String quantity;
  final bool bought;
}

class ShoppingGroup {
  const ShoppingGroup(this.name, this.items);

  final String name;
  final List<ShoppingItem> items;
}
