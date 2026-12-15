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
  const Ingredient(this.name, [this.amount = '']);

  /// Splits typed text at the first number: "Chicken 200 g" -> Chicken, 200 g.
  factory Ingredient.parse(String text) {
    final clean = text.trim().replaceAll(RegExp(r'\s+'), ' ');
    final match = RegExp(r'^(\D+?)\s+(\d.*)$').firstMatch(clean);
    return match == null ? Ingredient(clean) : Ingredient(match.group(1)!, match.group(2)!);
  }

  final String name;
  final String amount;

  String get text => amount.isEmpty ? name : '$name $amount';
}

/// One dish the family cooks. Price, calories and protein are for 1 serving.
class Dish {
  const Dish({
    this.id,
    required this.name,
    this.side,
    required this.mealType,
    required this.price,
    required this.calories,
    required this.protein,
    required this.vegetarian,
    required this.ingredients,
  });

  final int? id; // null until it is saved in the database
  final String name;
  final String? side;
  final MealType mealType;
  final int price; // Rs per serving
  final int calories; // kcal per serving
  final int protein; // g per serving
  final bool vegetarian;
  final List<Ingredient> ingredients;

  String get fullName => side == null ? name : '$name + $side';

  /// True when the dish name or an ingredient contains one of [foods].
  /// Whole words only, so "Chicken" does not match "Chickpeas".
  bool containsAny(Iterable<String> foods) {
    final words = _words([fullName, for (final i in ingredients) i.name].join(' '));
    return foods.any((food) {
      final wanted = _words(food);
      return wanted.isNotEmpty && words.containsAll(wanted);
    });
  }

  static Set<String> _words(String text) => {
        for (final word in text.toLowerCase().split(RegExp(r'[^a-z0-9]+')))
          if (word.isNotEmpty) word.length > 3 && word.endsWith('s') ? word.substring(0, word.length - 1) : word,
      };
}
