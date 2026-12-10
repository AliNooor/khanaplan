import 'dish.dart';

class DayInfo {
  const DayInfo(this.name, this.letter, this.date);

  final String name; // Monday
  final String letter; // M
  final int date; // 7
}

/// One day of the week plan: breakfast, lunch and dinner.
class DayPlan {
  DayPlan({required this.day, required this.meals});

  final DayInfo day;
  final List<Dish> meals;

  int get calories => meals.fold(0, (sum, d) => sum + d.calories);
  int get protein => meals.fold(0, (sum, d) => sum + d.protein);
  int get pricePerPerson => meals.fold(0, (sum, d) => sum + d.price);
}

class ShoppingItem {
  ShoppingItem(this.name, this.quantity, {this.bought = false});

  final String name;
  final String quantity;
  bool bought;
}

class ShoppingGroup {
  ShoppingGroup(this.name, this.items);

  final String name;
  final List<ShoppingItem> items;
}
