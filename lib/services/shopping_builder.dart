import '../models/plan.dart';

/// Adds up the ingredients of every planned meal for the whole family.
List<ShoppingGroup> buildShoppingList(WeekPlan plan, int familySize, Set<String> bought) {
  final names = <String, String>{}; // key -> name to show
  final totals = <String, Map<String, double>>{}; // key -> unit -> amount
  for (final dish in plan.days.expand((d) => d.dishes)) {
    for (final item in dish.ingredients) {
      final key = item.name.toLowerCase();
      names.putIfAbsent(key, () => item.name);
      final units = totals.putIfAbsent(key, () => {});
      final parsed = _parse(item.amount);
      if (parsed == null) continue; // no number, so only the name is listed
      var (amount, unit) = parsed;
      final pieceWeight = _pieceGrams[key];
      if (unit.isEmpty && pieceWeight != null) {
        amount *= pieceWeight;
        unit = 'g';
      }
      units[unit] = (units[unit] ?? 0) + amount * familySize;
    }
  }

  final groups = {
    for (final name in [..._groups.keys, 'Other']) name: <ShoppingItem>[]
  };
  final keys = names.keys.toList()..sort();
  for (final key in keys) {
    final quantity = totals[key]!.entries.map((e) => _format(e.value, e.key)).join(' + ');
    groups[_groupOf(key)]!.add(
      ShoppingItem(names[key]!, quantity.isEmpty ? 'as needed' : quantity, bought: bought.contains(key)),
    );
  }
  return [
    for (final entry in groups.entries)
      if (entry.value.isNotEmpty) ShoppingGroup(entry.key, entry.value),
  ];
}

/// The items that are still to buy as plain text, to paste into WhatsApp.
String shoppingListText(List<ShoppingGroup> groups) {
  final lines = <String>['KhanaPlan shopping list'];
  for (final group in groups) {
    final left = group.items.where((i) => !i.bought);
    if (left.isEmpty) continue;
    lines
      ..add('')
      ..add(group.name)
      ..addAll(left.map((i) => '- ${i.name}: ${i.quantity}'));
  }
  return lines.join('\n');
}

/// Average weight of one piece. These are sold by kg, not by number.
const _pieceGrams = {'onion': 110.0, 'tomatoes': 100.0, 'tomato': 100.0, 'potatoes': 150.0, 'potato': 150.0};

/// "1/2" -> (0.5, ''), "1 cup" -> (240, ml), "0.5 kg" -> (500, g)
(double, String)? _parse(String text) {
  final match = RegExp(r'^(\d+(?:\.\d+)?)(?:/(\d+))?\s*(.*)$').firstMatch(text.trim());
  if (match == null) return null;
  var value = double.parse(match.group(1)!);
  final divisor = double.tryParse(match.group(2) ?? '1')!;
  if (divisor != 0) value /= divisor;
  final unit = match.group(3)!.toLowerCase().trim();
  return switch (unit) {
    'g' || 'gram' || 'grams' => (value, 'g'),
    'kg' => (value * 1000, 'g'),
    'ml' => (value, 'ml'),
    'l' || 'litre' || 'liter' => (value * 1000, 'ml'),
    'cup' || 'cups' => (value * 240, 'ml'),
    'tbsp' => (value * 15, 'ml'),
    'tsp' => (value * 5, 'ml'),
    _ => (value, unit),
  };
}

String _format(double value, String unit) {
  if (unit == 'g' || unit == 'ml') {
    if (value >= 1000) return '${_short(value / 1000)} ${unit == 'g' ? 'kg' : 'L'}';
    return '${value.ceil()} $unit';
  }
  // Whole onions, eggs and rotis: you cannot buy half of one.
  return '${value.ceil()}${unit.isEmpty ? '' : ' $unit'}';
}

String _short(double value) {
  final text = ((value * 10).ceil() / 10).toStringAsFixed(1);
  return text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
}

String _groupOf(String item) {
  for (final group in _groups.entries) {
    if (group.value.any((word) => RegExp('\\b$word').hasMatch(item))) return group.key;
  }
  return 'Other';
}

const _groups = {
  'Vegetables': [
    'onion', 'tomato', 'potato', 'aloo', 'spinach', 'palak', 'sabzi', 'cauliflower', 'gobi', 'bhindi', 'peas', //
    'matar', 'baingan', 'chilli', 'garlic', 'ginger', 'carrot', 'lemon', 'cucumber', 'cabbage',
  ],
  'Grains and daal': [
    'atta', 'rice', 'roti', 'naan', 'daal', 'chana', 'chickpea', 'rajma', 'lobia', 'besan', 'suji', 'daliya', //
    'maida', 'bread', 'masoor', 'moong',
  ],
  'Meat and dairy': [
    'chicken', 'beef', 'mutton', 'fish', 'keema', 'egg', 'milk', 'yogurt', 'dahi', 'cream', 'cheese', 'butter', //
  ],
  'Pantry': ['cooking oil', 'oil', 'ghee', 'tea', 'sugar', 'salt', 'masala', 'spice'],
};
