import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:khanaplan/data/app_database.dart';
import 'package:khanaplan/data/dish_repository.dart';
import 'package:khanaplan/data/sample_dishes.dart';
import 'package:khanaplan/data/settings_repository.dart';
import 'package:khanaplan/models/dish.dart';
import 'package:khanaplan/models/home_settings.dart';
import 'package:khanaplan/services/planner.dart';
import 'package:khanaplan/state/app_state.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const _myDish = Dish(
  name: 'Test sabzi',
  side: 'roti',
  mealType: MealType.lunch,
  price: 45,
  calories: 400,
  protein: 12,
  vegetarian: true,
  ingredients: [Ingredient('Lauki', '250 g'), Ingredient('Roti', '2')],
);

void main() {
  sqfliteFfiInit();

  late Directory folder;
  late Database db;
  late DishRepository dishes;

  Future<Database> open() =>
      AppDatabase.open(factory: databaseFactoryFfi, path: '${folder.path}${Platform.pathSeparator}test.db');

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('khanaplan');
    db = await open();
    dishes = DishRepository(db);
  });

  tearDown(() async {
    await db.close();
    await folder.delete(recursive: true);
  });

  test('first run adds 30 sample dishes with their ingredients', () async {
    final all = await dishes.find();
    expect(all.length, 30);
    expect(all.every((d) => d.ingredients.isNotEmpty), isTrue);
  });

  test('create, read, update and delete a dish', () async {
    final id = await dishes.save(_myDish);
    var saved = (await dishes.find(query: 'test sabzi')).single;
    expect(saved.fullName, 'Test sabzi + roti');
    expect(saved.ingredients.map((i) => i.text), ['Lauki 250 g', 'Roti 2']);

    await dishes.save(Dish(
      id: id, name: 'Test sabzi', mealType: MealType.dinner, price: 99, calories: 410, protein: 13, //
      vegetarian: false, ingredients: const [Ingredient('Lauki', '300 g')],
    ));
    saved = (await dishes.find(query: 'test sabzi')).single;
    expect((saved.id, saved.price, saved.side, saved.mealType), (id, 99, null, MealType.dinner));
    expect(saved.ingredients.single.amount, '300 g');

    await dishes.delete(id);
    expect(await dishes.find(query: 'test sabzi'), isEmpty);
    expect(await db.query('ingredients', where: 'dish_id = ?', whereArgs: [id]), isEmpty);
  });

  test('search, filter and sort', () async {
    final chicken = await dishes.find(query: 'CHICKEN');
    expect(chicken.length, 4);
    final dinner = await dishes.find(type: MealType.dinner, sort: DishSort.proteinHigh);
    expect(dinner.every((d) => d.mealType == MealType.dinner), isTrue);
    for (var i = 1; i < dinner.length; i++) {
      expect(dinner[i - 1].protein, greaterThanOrEqualTo(dinner[i].protein));
    }
    expect(await dishes.find(query: '%'), isEmpty, reason: '% is text, not a wildcard');
    expect(await dishes.find(query: "x'; DROP TABLE dishes; --"), isEmpty);
    expect((await dishes.find()).length, 30);
  });

  test('database refuses wrong values', () async {
    const bad = Dish(
      name: 'Free food', mealType: MealType.lunch, price: 0, calories: 1, protein: 0, //
      vegetarian: true, ingredients: [],
    );
    await expectLater(dishes.save(bad), throwsA(isA<DatabaseException>()));
  });

  test('settings are saved and read back', () async {
    final repo = SettingsRepository(db);
    expect((await repo.load()).weeklyBudget, 7500);
    await repo.save(const HomeSettings(
      weeklyBudget: 9000, familySize: 5, goal: Goal.lose, avoidFoods: ['Beef', 'Fish'], //
      reminderDay: 6, reminderHour: 8, reminderMinute: 30,
    ));
    final s = await repo.load();
    expect((s.weeklyBudget, s.familySize, s.goal), (9000, 5, Goal.lose));
    expect(s.avoidFoods, ['Beef', 'Fish']);
    expect((s.reminderDay, s.reminderHour, s.reminderMinute), (6, 8, 30));
  });

  test('everything is still there after closing and opening the app', () async {
    var state = AppState(openDatabase: () async => db);
    await state.load();
    await state.saveDish(_myDish);
    await state.saveSettings(const HomeSettings(weeklyBudget: 8000, avoidFoods: ['Beef']));
    expect(await state.createPlan(), isA<PlanReady>());
    final meals = [for (final d in state.plan!.days) ...d.dishes.map((m) => m.name)];
    final item = state.shoppingList.first.items.first;
    await state.setBought(item, bought: true);

    await db.close();
    db = await open();
    state = AppState(openDatabase: () async => db);
    await state.load();
    expect(state.dishes.length, 31);
    expect(state.settings.weeklyBudget, 8000);
    expect([for (final d in state.plan!.days) ...d.dishes.map((m) => m.name)], meals);
    expect(state.shoppingList.first.items.first.bought, isTrue);
  });

  test('deleting a planned dish empties its meals, and a swap fills them', () async {
    final state = AppState(openDatabase: () async => db);
    await state.load();
    await state.createPlan();
    final dish = state.plan!.days[0].meals[MealType.dinner]!;
    final uses = state.plan!.timesUsed(dish.id);
    await state.deleteDish(dish.id!);
    expect(state.plan!.mealCount, 21 - uses);
    final option = state.swapOptions(MealType.dinner, null).first;
    await state.setMeal(0, option);
    expect(state.plan!.days[0].meals[MealType.dinner]!.id, option.id);
  });

  test('reset puts sample values back and keeps own dishes; delete all empties', () async {
    final state = AppState(openDatabase: () async => db);
    await state.load();
    await state.saveDish(_myDish);
    await state.deleteDish(state.dishes.firstWhere((d) => d.name == 'Daliya').id!);
    await state.loadSampleDishes();
    expect(state.dishes.length, sampleDishes.length + 1);
    await state.createPlan();
    await state.deleteAllData();
    expect(state.dishes, isEmpty);
    expect(state.plan, isNull);
    expect(state.settings.weeklyBudget, 7500);
  });

  test('missing samples come back without changing edited prices', () async {
    final state = AppState(openDatabase: () async => db);
    await state.load();
    final halwa = state.dishes.first;
    final edited = Dish(
      id: halwa.id, name: halwa.name, side: halwa.side, mealType: halwa.mealType, price: 321, //
      calories: halwa.calories, protein: halwa.protein, vegetarian: halwa.vegetarian, ingredients: halwa.ingredients,
    );
    await state.saveDish(edited);
    await state.deleteDish(state.dishes.firstWhere((d) => d.id != halwa.id).id!);
    expect(await state.hasMissingSamples(), isTrue);
    await state.addMissingSamples();
    expect(state.dishes.length, sampleDishes.length);
    expect(await state.hasMissingSamples(), isFalse);
    expect(state.dishById(halwa.id!)!.price, 321);
  });

  test('a database that cannot open shows an error, not a crash', () async {
    final state = AppState(openDatabase: () async => throw const FileSystemException('disk full'));
    await state.load();
    expect((state.failed, state.loading), (true, false));
  });
}
