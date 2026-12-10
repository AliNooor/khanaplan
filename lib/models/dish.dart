import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

enum MealType { breakfast, lunch, dinner }

extension MealTypeX on MealType {
  String get label => switch (this) {
        MealType.breakfast => 'Breakfast',
        MealType.lunch => 'Lunch',
        MealType.dinner => 'Dinner',
      };

  IconData get icon => switch (this) {
        MealType.breakfast => LucideIcons.sunrise,
        MealType.lunch => LucideIcons.sun,
        MealType.dinner => LucideIcons.moon,
      };
}

class Ingredient {
  const Ingredient(this.name, this.amount);

  final String name;
  final String amount;
}

/// One dish the family cooks. Price, calories and protein are for 1 serving.
class Dish {
  const Dish({
    required this.id,
    required this.name,
    this.side,
    required this.mealType,
    required this.price,
    required this.calories,
    required this.protein,
    required this.vegetarian,
    required this.ingredients,
  });

  final String id;
  final String name;
  final String? side;
  final MealType mealType;
  final int price; // Rs per serving
  final int calories; // kcal per serving
  final int protein; // g per serving
  final bool vegetarian;
  final List<Ingredient> ingredients;

  String get fullName => side == null ? name : '$name + $side';
}
