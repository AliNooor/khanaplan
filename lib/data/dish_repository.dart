import 'package:sqflite/sqflite.dart';

import '../models/dish.dart';

enum DishSort { priceLow, priceHigh, proteinHigh, proteinLow }

extension DishSortX on DishSort {
  String get label => switch (this) {
        DishSort.priceLow => 'Price: low to high',
        DishSort.priceHigh => 'Price: high to low',
        DishSort.proteinHigh => 'Protein: high to low',
        DishSort.proteinLow => 'Protein: low to high',
      };

  String get _orderBy => switch (this) {
        DishSort.priceLow => 'price ASC, name',
        DishSort.priceHigh => 'price DESC, name',
        DishSort.proteinHigh => 'protein DESC, name',
        DishSort.proteinLow => 'protein ASC, name',
      };
}

/// Create, read, update and delete for dishes and their ingredients.
class DishRepository {
  const DishRepository(this._db);

  final Database _db;

  /// Search by name, filter by meal type and sort, all done by SQLite.
  Future<List<Dish>> find({String query = '', MealType? type, DishSort sort = DishSort.priceLow}) async {
    final where = <String>[];
    final args = <Object?>[];
    final text = query.trim();
    if (text.isNotEmpty) {
      // % and _ mean "anything" in LIKE, so typed ones are escaped.
      final safe = text.replaceAllMapped(RegExp(r'[\\%_]'), (m) => '\\${m[0]}');
      where.add(r"(name || ' + ' || COALESCE(side, '')) LIKE ? ESCAPE '\'");
      args.add('%$safe%');
    }
    if (type != null) {
      where.add('meal_type = ?');
      args.add(type.name);
    }
    final rows = await _db.query(
      'dishes',
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: args,
      orderBy: sort._orderBy,
    );
    final ingredients = <int, List<Ingredient>>{};
    for (final row in await _db.query('ingredients', orderBy: 'id')) {
      (ingredients[row['dish_id'] as int] ??= []).add(Ingredient(row['name'] as String, row['amount'] as String));
    }
    return [for (final row in rows) _fromRow(row, ingredients[row['id']] ?? const [])];
  }

  /// Adds a new dish (no id) or updates an existing one. Returns its id.
  Future<int> save(Dish dish) => _db.transaction((txn) async {
        var id = dish.id;
        if (id == null) {
          id = await txn.insert('dishes', _toRow(dish));
        } else {
          final changed = await txn.update('dishes', _toRow(dish), where: 'id = ?', whereArgs: [id]);
          if (changed == 0) throw StateError('This dish no longer exists');
          // A dish can only stay in plan slots of its own meal type.
          await txn.delete('plan_meals', where: 'dish_id = ? AND meal_type <> ?', whereArgs: [id, dish.mealType.name]);
        }
        await _replaceIngredients(txn, id, dish.ingredients);
        return id;
      });

  /// Its ingredients and plan meals are removed too (ON DELETE CASCADE).
  Future<void> delete(int id) => _db.delete('dishes', where: 'id = ?', whereArgs: [id]);

  Future<void> deleteAll() => _db.delete('dishes');

  /// Adds the sample dishes, or puts back their first values if they exist.
  /// Dishes the user added are not touched. With [onlyMissing] the samples
  /// that are still saved keep the user's changes.
  Future<void> loadSamples(List<Dish> samples, {bool onlyMissing = false}) => _db.transaction((txn) async {
        for (var i = 0; i < samples.length; i++) {
          final found = await txn.query('dishes', columns: ['id'], where: 'sample_no = ?', whereArgs: [i]);
          final int id;
          if (found.isEmpty) {
            id = await txn.insert('dishes', {..._toRow(samples[i]), 'sample_no': i});
          } else if (onlyMissing) {
            continue;
          } else {
            id = found.first['id'] as int;
            await txn.update('dishes', _toRow(samples[i]), where: 'id = ?', whereArgs: [id]);
            await txn.delete('plan_meals',
                where: 'dish_id = ? AND meal_type <> ?', whereArgs: [id, samples[i].mealType.name]);
          }
          await _replaceIngredients(txn, id, samples[i].ingredients);
        }
      });

  /// How many sample dishes are saved right now.
  Future<int> countSamples() async =>
      (await _db.query('dishes', columns: ['id'], where: 'sample_no IS NOT NULL')).length;

  Future<void> _replaceIngredients(Transaction txn, int dishId, List<Ingredient> items) async {
    await txn.delete('ingredients', where: 'dish_id = ?', whereArgs: [dishId]);
    final batch = txn.batch();
    for (final item in items) {
      batch.insert('ingredients', {'dish_id': dishId, 'name': item.name, 'amount': item.amount});
    }
    await batch.commit(noResult: true);
  }

  static Map<String, Object?> _toRow(Dish dish) => {
        'name': dish.name,
        'side': dish.side,
        'meal_type': dish.mealType.name,
        'price': dish.price,
        'calories': dish.calories,
        'protein': dish.protein,
        'vegetarian': dish.vegetarian ? 1 : 0,
      };

  static Dish _fromRow(Map<String, Object?> row, List<Ingredient> ingredients) => Dish(
        id: row['id'] as int,
        name: row['name'] as String,
        side: row['side'] as String?,
        mealType: MealType.values.byName(row['meal_type'] as String),
        price: row['price'] as int,
        calories: row['calories'] as int,
        protein: row['protein'] as int,
        vegetarian: row['vegetarian'] == 1,
        ingredients: ingredients,
      );
}
