import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'dish_repository.dart';
import 'sample_dishes.dart';

/// Opens the SQLite database and creates the tables on first run.
/// Only the files in lib/data/ contain SQL; screens never touch the database.
class AppDatabase {
  AppDatabase._();

  static const fileName = 'khanaplan.db';
  static const version = 1;

  /// On Android this is a real file on the phone. In a browser SQLite runs as
  /// WebAssembly and the file is kept in the browser's storage.
  /// Tests pass their own [factory] and [path].
  static Future<Database> open({DatabaseFactory? factory, String? path}) async {
    final dbFactory = factory ?? (kIsWeb ? databaseFactoryFfiWeb : databaseFactory);
    final dbPath = path ?? (kIsWeb ? fileName : p.join(await dbFactory.getDatabasesPath(), fileName));
    return dbFactory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: version,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: (db, _) async {
          final batch = db.batch();
          _tables.forEach(batch.execute);
          await batch.commit(noResult: true);
          // A new user starts with 30 sample dishes they can edit or delete.
          await DishRepository(db).loadSamples(sampleDishes);
        },
      ),
    );
  }

  static const _tables = [
    '''
    CREATE TABLE dishes (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL CHECK (length(trim(name)) > 0),
      side TEXT,
      meal_type TEXT NOT NULL CHECK (meal_type IN ('breakfast', 'lunch', 'dinner')),
      price INTEGER NOT NULL CHECK (price > 0),
      calories INTEGER NOT NULL CHECK (calories > 0),
      protein INTEGER NOT NULL CHECK (protein >= 0),
      vegetarian INTEGER NOT NULL DEFAULT 0,
      sample_no INTEGER UNIQUE
    )''',
    '''
    CREATE TABLE ingredients (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      dish_id INTEGER NOT NULL REFERENCES dishes(id) ON DELETE CASCADE,
      name TEXT NOT NULL,
      amount TEXT NOT NULL DEFAULT ''
    )''',
    'CREATE INDEX idx_ingredients_dish ON ingredients(dish_id)',
    '''
    CREATE TABLE plans (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      week_start TEXT NOT NULL
    )''',
    '''
    CREATE TABLE plan_meals (
      plan_id INTEGER NOT NULL REFERENCES plans(id) ON DELETE CASCADE,
      day INTEGER NOT NULL CHECK (day BETWEEN 0 AND 6),
      meal_type TEXT NOT NULL,
      dish_id INTEGER NOT NULL REFERENCES dishes(id) ON DELETE CASCADE,
      PRIMARY KEY (plan_id, day, meal_type)
    )''',
    '''
    CREATE TABLE shopping_ticks (
      plan_id INTEGER NOT NULL REFERENCES plans(id) ON DELETE CASCADE,
      item TEXT NOT NULL,
      PRIMARY KEY (plan_id, item)
    )''',
    '''
    CREATE TABLE settings (
      id INTEGER PRIMARY KEY CHECK (id = 1),
      weekly_budget INTEGER NOT NULL,
      family_size INTEGER NOT NULL,
      goal TEXT NOT NULL,
      max_twice INTEGER NOT NULL,
      reminder_on INTEGER NOT NULL,
      reminder_day INTEGER NOT NULL,
      reminder_hour INTEGER NOT NULL,
      reminder_minute INTEGER NOT NULL
    )''',
    'CREATE TABLE avoid_foods (name TEXT PRIMARY KEY COLLATE NOCASE)',
  ];
}
