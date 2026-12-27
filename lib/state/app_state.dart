import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import '../data/app_database.dart';
import '../data/dish_repository.dart';
import '../data/plan_repository.dart';
import '../data/sample_dishes.dart';
import '../data/settings_repository.dart';
import '../models/dish.dart';
import '../models/home_settings.dart';
import '../models/plan.dart';
import '../services/planner.dart';
import '../services/reminder_service.dart';
import '../services/shopping_builder.dart';

/// Connects the screens to the database. Every change is saved first, then
/// read back from SQLite, then the screens rebuild.
class AppState extends ChangeNotifier {
  AppState({Future<Database> Function()? openDatabase, ReminderService? reminders})
      : _openDatabase = openDatabase ?? AppDatabase.open,
        reminders = reminders ?? ReminderService();

  final Future<Database> Function() _openDatabase;
  final ReminderService reminders;

  late DishRepository _dishRepo;
  late PlanRepository _planRepo;
  late SettingsRepository _settingsRepo;

  bool loading = true;
  bool failed = false;
  List<Dish> dishes = const [];
  HomeSettings settings = const HomeSettings();
  WeekPlan? plan;
  Set<String> _ticks = const {};

  /// Selected bottom tab. A new plan switches to the Week tab.
  final tab = ValueNotifier<int>(0);

  Future<void> load() async {
    loading = true;
    failed = false;
    notifyListeners();
    try {
      // The app must never wait forever: after 30 seconds the user gets a
      // message with a Try again button.
      final db = await _openDatabase().timeout(const Duration(seconds: 30));
      _dishRepo = DishRepository(db);
      _planRepo = PlanRepository(db);
      _settingsRepo = SettingsRepository(db);
      settings = await _settingsRepo.load();
      await _reload();
    } catch (e) {
      debugPrint('Could not open the database: $e');
      failed = true;
    }
    loading = false;
    notifyListeners();
  }

  Future<void> _reload() async {
    dishes = await _dishRepo.find();
    plan = await _planRepo.load(dishes);
    _ticks = plan == null ? const {} : await _planRepo.loadTicks(plan!.id);
    notifyListeners();
  }

  // Dishes

  Future<List<Dish>> findDishes({String query = '', MealType? type, DishSort sort = DishSort.priceLow}) =>
      _dishRepo.find(query: query, type: type, sort: sort);

  Dish? dishById(int id) => dishes.where((d) => d.id == id).firstOrNull;

  /// True when another dish has the same name and meal type.
  bool isDuplicate(Dish dish) => dishes.any(
      (d) => d.id != dish.id && d.mealType == dish.mealType && d.fullName.toLowerCase() == dish.fullName.toLowerCase());

  Future<void> saveDish(Dish dish) async {
    await _dishRepo.save(dish);
    await _reload();
  }

  Future<void> deleteDish(int id) async {
    await _dishRepo.delete(id);
    await _reload();
  }

  /// Puts all sample dishes back with their first values.
  Future<void> loadSampleDishes() async {
    await _dishRepo.loadSamples(sampleDishes);
    await _reload();
  }

  /// Brings back only the deleted sample dishes, so changed prices stay.
  Future<void> addMissingSamples() async {
    await _dishRepo.loadSamples(sampleDishes, onlyMissing: true);
    await _reload();
  }

  Future<bool> hasMissingSamples() async => await _dishRepo.countSamples() < sampleDishes.length;

  // Home details and plan

  Future<void> saveSettings(HomeSettings value) async {
    await _settingsRepo.save(value);
    settings = value;
    notifyListeners();
  }

  /// Builds and saves a new week from the saved dishes and settings.
  /// The old plan stays when no new plan is possible.
  Future<PlanResult> createPlan({DateTime? today}) async {
    final result = buildPlan(dishes, settings);
    if (result is PlanReady) {
      await _planRepo.replace(planWeekStart(today ?? DateTime.now()), result.days);
      await _reload();
      tab.value = 0;
    }
    return result;
  }

  /// Removes the week and its shopping list. Dishes and settings stay.
  Future<void> clearPlan() async {
    await _planRepo.deleteAll();
    await _reload();
  }

  /// Planned meals with a food the user added to "Foods to avoid" later.
  int get avoidedMeals =>
      plan == null ? 0 : plan!.days.expand((d) => d.dishes).where((d) => d.containsAny(settings.avoidFoods)).length;

  /// Whole week for the whole family, in rupees.
  int get planCost => (plan?.pricePerPerson ?? 0) * settings.familySize;

  /// Dishes that may replace [current]: same meal type, no food to avoid, and
  /// not already used the maximum number of times.
  List<Dish> swapOptions(MealType type, Dish? current) => [
        for (final d in dishes)
          if (d.mealType == type &&
              d.id != current?.id &&
              !d.containsAny(settings.avoidFoods) &&
              plan!.timesUsed(d.id) < settings.maxUses)
            d,
      ];

  Future<void> setMeal(int day, Dish dish) async {
    await _planRepo.setMeal(plan!.id, day, dish.mealType, dish.id!);
    await _reload();
  }

  // Shopping list

  List<ShoppingGroup> get shoppingList =>
      plan == null ? const [] : buildShoppingList(plan!, settings.familySize, _ticks);

  Future<void> setBought(ShoppingItem item, {required bool bought}) async {
    await _planRepo.setTick(plan!.id, item.name.toLowerCase(), bought: bought);
    _ticks = await _planRepo.loadTicks(plan!.id);
    notifyListeners();
  }

  Future<void> clearBought() async {
    await _planRepo.clearTicks(plan!.id);
    _ticks = const {};
    notifyListeners();
  }

  // Weekly reminder

  /// Turns the reminder on or off. It only turns on when notifications are
  /// allowed; otherwise the switch stays off and the caller shows why.
  Future<ReminderResult> setReminder({required bool on}) async {
    if (!on) {
      await reminders.cancelWeekly();
      await saveSettings(settings.copyWith(reminderOn: false));
      return ReminderResult.ok;
    }
    var result = await reminders.askPermission();
    if (result == ReminderResult.ok) result = await _schedule(settings);
    if (result == ReminderResult.ok) await saveSettings(settings.copyWith(reminderOn: true));
    return result;
  }

  Future<ReminderResult> setReminderTime({int? day, int? hour, int? minute}) async {
    final next = settings.copyWith(reminderDay: day, reminderHour: hour, reminderMinute: minute);
    await saveSettings(next);
    return next.reminderOn ? _schedule(next) : ReminderResult.ok;
  }

  Future<ReminderResult> sendTestNotification() async {
    final allowed = await reminders.askPermission();
    return allowed == ReminderResult.ok ? reminders.showTest() : allowed;
  }

  /// On app start: schedules again, or turns the switch off when the user has
  /// blocked notifications in the phone settings since last time.
  Future<void> restoreReminder() async {
    if (failed || !settings.reminderOn) return;
    final allowed = await reminders.checkPermission();
    if (allowed == ReminderResult.ok) {
      await _schedule(settings);
    } else if (allowed == ReminderResult.denied) {
      await saveSettings(settings.copyWith(reminderOn: false));
    }
  }

  Future<ReminderResult> _schedule(HomeSettings s) =>
      reminders.scheduleWeekly(weekday: s.reminderDay, hour: s.reminderHour, minute: s.reminderMinute);

  // Data tools

  Future<void> deleteAllData() async {
    await reminders.cancelWeekly();
    await _planRepo.deleteAll();
    await _dishRepo.deleteAll();
    await saveSettings(const HomeSettings());
    await _reload();
  }

  @override
  void dispose() {
    tab.dispose();
    super.dispose();
  }
}
