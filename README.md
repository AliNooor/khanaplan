# KhanaPlan

A phone app that plans a week of healthy Pakistani home meals inside your grocery budget.

- **Course:** Mobile Application Development
- **Group:** Solo. Ali Noor Awan (B24S0790CS044)
- **Stage:** Assignment 3, data and functionality. The app now works with a real SQLite database, and all data stays after the app is closed.

## Features

| Requirement | Feature | Status |
|---|---|---|
| FR-01 to FR-04 | Add, view, edit and delete dishes (delete asks first) | Done |
| FR-05 | Search by name, filter by meal type, sort by price or protein | Done |
| FR-06 | Weekly budget, family size, goal and foods to avoid | Done |
| FR-07 | Planner: 21 meals inside the budget, no dish more than 2 times | Done |
| FR-08 | Weekly local notification on a chosen day and time | Done |
| FR-09 | Shopping list made from the plan, with ticks | Done (planned for A4) |
| FR-10 | Swap one meal | Done (planned for A4) |
| FR-11 | Message with the lowest budget that works | Done (planned for A4) |
| FR-12 | Cloud backup | Not started (Could) |

## Tech stack

Flutter 3.50 (Material 3), Dart 3.14, SQLite (`sqflite`), `provider`, `flutter_local_notifications` with `timezone`,
`lucide_icons_flutter`, and the Inter font (bundled, so the app needs no internet).

## Setup

1. Install Flutter (stable): https://docs.flutter.dev/get-started/install
2. Get the code and the packages:

```bash
git clone https://github.com/AliNooor/khanaplan.git
cd khanaplan
flutter pub get
```

3. Run it on an Android phone or emulator (Android SDK 37 is needed to build):

```bash
flutter run
```

**No Android SDK?** Every push builds an APK on GitHub. Open the newest green run in the
[Actions tab](https://github.com/AliNooor/khanaplan/actions), download `khanaplan-apk` and install it on a phone.

**In a browser:**

```bash
flutter run -d web-server --web-port 8080
```

Then open http://localhost:8080 in Chrome. Use this and not `flutter run -d chrome`, because that one opens a
temporary Chrome profile that forgets all data when it closes. Keep the same port, because the browser saves
data per address. In a browser the weekly reminder only works while the app
is open; on Android the phone keeps it scheduled when the app is closed.

## Database

SQLite file `khanaplan.db`, created on the first start with 30 starter dishes that the user can edit or delete.

| Table | Fields |
|---|---|
| `dishes` | id, name, side, meal_type, price, calories, protein, vegetarian, sample_no |
| `ingredients` | id, dish_id → dishes, name, amount |
| `plans` | id, week_start |
| `plan_meals` | plan_id → plans, day, meal_type, dish_id → dishes |
| `shopping_ticks` | plan_id → plans, item |
| `settings` | one row: weekly_budget, family_size, goal, max_twice, reminder_on, reminder_day, reminder_hour, reminder_minute |
| `avoid_foods` | name |

Deleting a dish also deletes its ingredients and its meals in the plan (`ON DELETE CASCADE`).

## Code structure

```
lib/
  main.dart              App start, opens Make a plan when the notification is tapped
  app_router.dart        Named routes for the pushed screens
  data/                  The only place with SQL: tables, repositories, starter dishes
  models/                Dish, WeekPlan, HomeSettings
  services/              Planner, shopping list builder, weekly reminder
  state/app_state.dart   Connects the screens to the database (provider)
  screens/               The 7 screens and the tab shell
  widgets/               Shared components
  theme/, utils/         Style guide, rupee and date format, form checks
test/                    Unit and database tests
tool/android_check.py    Full check of the app on an Android emulator
```

## Tests

```bash
flutter test
```

23 tests: database CRUD, search, filter and sort, data after reopening, planner rules, reminder dates, shopping
list, form checks and the dish form and settings rows. GitHub Actions also installs the APK on an Android 14 emulator (Pixel 7) and runs
`tool/android_check.py`, which adds, edits and deletes a dish, restarts the app in airplane mode, denies and
allows notifications, and taps the notification.

## Screens

Week (start), Make a plan, My dishes, Dish detail, Add / edit dish, Shopping list, Settings.
Screenshots are in [docs/screenshots](docs/screenshots). Reports are in [docs](docs).
