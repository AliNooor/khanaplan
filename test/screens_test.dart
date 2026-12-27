import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:khanaplan/data/app_database.dart';
import 'package:khanaplan/main.dart';
import 'package:khanaplan/models/dish.dart';
import 'package:khanaplan/models/home_settings.dart';
import 'package:khanaplan/screens/dish_form_screen.dart';
import 'package:khanaplan/state/app_state.dart';
import 'package:khanaplan/theme/app_theme.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// The whole app with a real SQLite database in memory: what the user sees
/// when something is empty, wrong or missing.
void main() {
  late Database db;
  late AppState state;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    sqfliteFfiInit();
    GoogleFonts.config.allowRuntimeFetching = false;
    for (final weight in [FontWeight.w400, FontWeight.w500, FontWeight.w600, FontWeight.w700]) {
      GoogleFonts.inter(fontWeight: weight);
    }
    await GoogleFonts.pendingFonts();
  });

  /// Database work needs real time, screens need pumped frames: do both.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 15)));
      await tester.pump(const Duration(milliseconds: 120));
    }
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(finder);
    await settle(tester);
  }

  Future<void> openApp(WidgetTester tester, {Future<void> Function()? before}) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625; // Pixel 7
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      db = await AppDatabase.open(factory: databaseFactoryFfiNoIsolate, path: inMemoryDatabasePath);
      state = AppState(openDatabase: () async => db);
      await state.load();
      await before?.call();
    });
    addTearDown(() => db.close());
    await tester.pumpWidget(KhanaPlanApp(state: state));
    await settle(tester);
  }

  testWidgets('no dishes: Week offers the sample dishes, then a plan can be made', (tester) async {
    await openApp(tester, before: () => state.deleteAllData());
    expect(find.text('No dishes saved'), findsOneWidget);
    await tap(tester, find.text('Load sample dishes').first);
    expect(state.dishes.length, 30);
    expect(find.text('No plan yet'), findsOneWidget);
  });

  testWidgets('not enough dishes: the message loads the samples and makes the week', (tester) async {
    await openApp(tester, before: () => state.deleteAllData());
    await tester.runAsync(() => state.saveDish(const Dish(
          name: 'My daal', mealType: MealType.lunch, price: 50, calories: 400, protein: 15, //
          vegetarian: true, ingredients: [Ingredient('Daal', '100 g')],
        )));
    await settle(tester);
    await tap(tester, find.text('Make a plan').first);
    await tap(tester, find.text('Create my week'));
    expect(find.text('Not enough breakfast dishes'), findsOneWidget);
    await tap(tester, find.text('Load sample dishes'));
    expect(state.dishes.length, 31, reason: 'the own dish stays');
    expect(state.plan?.mealCount, 21);
  });

  testWidgets('budget too low: one tap uses the lowest budget that works', (tester) async {
    await openApp(tester);
    await tap(tester, find.text('Make a plan').first);
    await tester.enterText(find.byType(TextFormField), '2000');
    await tap(tester, find.text('Create my week'));
    expect(find.text('No plan fits Rs 2,000'), findsOneWidget);
    await tap(tester, find.textContaining(RegExp(r'^Use Rs ')));
    expect(state.plan?.mealCount, 21);
    expect(state.settings.weeklyBudget, greaterThan(2000));
    expect(state.planCost, lessThanOrEqualTo(state.settings.weeklyBudget));
  });

  testWidgets('clear plan asks first and keeps the dishes', (tester) async {
    await openApp(tester, before: () => state.createPlan());
    await tester.scrollUntilVisible(find.text('Clear this plan'), 200, scrollable: find.byType(Scrollable).first);
    await tap(tester, find.text('Clear this plan'));
    await tap(tester, find.text('Cancel'));
    expect(state.plan, isNotNull);
    await tap(tester, find.text('Clear this plan'));
    await tap(tester, find.text('Clear plan'));
    expect(state.plan, isNull);
    expect(state.dishes.length, 30);
    expect(find.text('No plan yet'), findsOneWidget);
  });

  testWidgets('Week tells about empty meals and foods to avoid', (tester) async {
    await openApp(tester, before: () => state.createPlan(today: DateTime.now()));
    final dinner = state.plan!.days.first.meals[MealType.dinner]!;
    final uses = state.plan!.timesUsed(dinner.id);
    final food = state.plan!.days.first.meals[MealType.breakfast]!.ingredients.first.name;
    await tester.runAsync(() async {
      await state.deleteDish(dinner.id!);
      await state.saveSettings(state.settings.copyWith(avoidFoods: [food]));
    });
    await settle(tester);
    expect(find.textContaining(uses == 1 ? '1 meal in this week is empty' : '$uses meals in this week are empty'),
        findsOneWidget);
    expect(find.textContaining('a food you avoid'), findsOneWidget);
  });

  testWidgets('swap can be undone', (tester) async {
    await openApp(tester, before: () => state.createPlan());
    final day = state.plan!.days.indexWhere((d) => DateUtils.isSameDay(d.date, DateTime.now()));
    Dish? breakfast() => state.plan!.days[day < 0 ? 0 : day].meals[MealType.breakfast];
    final before = breakfast()!;
    await tap(tester, find.byTooltip('Swap breakfast'));
    final option = state.swapOptions(MealType.breakfast, before).first;
    await tap(tester, find.text(option.fullName).last);
    expect(breakfast()!.id, option.id);
    await tap(tester, find.text('Undo'));
    expect(breakfast()!.id, before.id);
  });

  testWidgets('shopping list can be copied without the bought items', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String;
      return null;
    });
    await openApp(tester, before: () async {
      await state.createPlan();
      await state.setBought(state.shoppingList.first.items.first, bought: true);
    });
    await tap(tester, find.text('Shopping'));
    await tap(tester, find.byTooltip('Copy list'));
    final items = state.shoppingList.expand((g) => g.items).toList();
    expect(copied, contains('- ${items[1].name}: ${items[1].quantity}'));
    expect(copied, isNot(contains('- ${items[0].name}:')));
    expect(find.textContaining('List copied'), findsOneWidget);
  });

  testWidgets('empty shopping list leads to Make a plan', (tester) async {
    await openApp(tester);
    await tap(tester, find.text('Shopping'));
    expect(find.text('No shopping list yet'), findsOneWidget);
    await tap(tester, find.text('Make a plan').last);
    expect(find.text('Create my week'), findsOneWidget);
  });

  testWidgets('leaving the dish form asks only when something changed', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const DishFormScreen())),
          child: const Text('Open form'),
        ),
      ),
    ));
    Future<void> open() async {
      await tester.tap(find.text('Open form'));
      await tester.pumpAndSettle();
    }

    await open();
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Open form'), findsOneWidget, reason: 'nothing typed, so no question');

    await open();
    await tester.enterText(find.byType(TextFormField).first, 'Lauki');
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Leave without saving?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Lauki'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Leave'));
    await tester.pumpAndSettle();
    expect(find.text('Open form'), findsOneWidget);
  });
}
