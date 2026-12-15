import 'format.dart';

/// Input checks for the two forms. Each returns an error message or null.
class Validators {
  Validators._();

  static const minBudget = 1000;
  static const maxBudget = 200000;

  static String? dishName(String? value) {
    final name = (value ?? '').trim();
    if (name.isEmpty) return 'Dish name cannot be empty';
    if (name.length < 3) return 'Dish name needs at least 3 letters';
    if (name.length > 50) return 'Dish name can have at most 50 letters';
    if (!RegExp(r'\p{L}', unicode: true).hasMatch(name)) return 'Dish name must have letters';
    return null;
  }

  static String? price(String? value) => _number(value, min: 1, max: 5000);
  static String? calories(String? value) => _number(value, min: 1, max: 3000);
  static String? protein(String? value) => _number(value, min: 0, max: 200);

  static String? budget(String? value) {
    final amount = int.tryParse((value ?? '').trim());
    if (amount == null) return 'Enter your weekly budget in rupees';
    if (amount < minBudget) return 'Budget must be at least ${formatRs(minBudget)}';
    if (amount > maxBudget) return 'Budget can be at most ${formatRs(maxBudget)}';
    return null;
  }

  static String? _number(String? value, {required int min, required int max}) {
    final number = int.tryParse((value ?? '').trim());
    if (number == null) return 'Enter a number';
    if (number < min) return min == 1 ? 'Must be more than 0' : 'Must be $min or more';
    if (number > max) return 'Must be ${groupThousands(max)} or less';
    return null;
  }
}
