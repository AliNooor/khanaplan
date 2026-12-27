# KhanaPlan

A phone app that plans a week of healthy Pakistani home meals inside your grocery budget.

- **Course:** Mobile Application Development
- **Group:** Solo. Ali Noor Awan (B24S0790CS044)
- **Version:** 1.0 (Assignment 4, final delivery)
- **Download the Android app:** [latest release](https://github.com/AliNooor/khanaplan/releases/latest)

## Final features

| Requirement | Feature | Priority | Status |
|---|---|---|---|
| FR-01 to FR-04 | Add, view, edit and delete dishes. Delete asks first, and unsaved changes are not lost by mistake | Must | Done |
| FR-05 | Search by name, filter by meal type, sort by price or protein | Must | Done |
| FR-06 | Weekly budget, family size, goal and foods to avoid | Must | Done |
| FR-07 | Planner: 21 meals inside the budget, no dish more than 2 times | Must | Done |
| FR-08 | Weekly notification on a chosen day and time | Must | Done |
| FR-09 | Shopping list made from the plan, with ticks. The list can be copied to WhatsApp | Should | Done |
| FR-10 | Swap one meal, with Undo | Should | Done |
| FR-11 | Message with the lowest budget that works, and a button to use it | Should | Done |
| FR-12 | Cloud backup | Could | Not done |

New in version 1.0: clear only the week plan, load missing sample dishes from the error message, notes on the Week
screen (week is over, empty meals, foods to avoid), Undo after a swap, copy the shopping list, a question before
unsaved changes are lost, the date of the next reminder, and an own app icon.

## Install the app on an Android phone

1. Open the [latest release](https://github.com/AliNooor/khanaplan/releases/latest) on the phone and download the APK.
2. Open the file and allow the installation from this source when Android asks.
3. If an older KhanaPlan is installed and Android refuses, uninstall the old one first (this deletes its data).

## Setup for developers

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

4. Build the release APK (saved in `build/app/outputs/flutter-apk/`):

```bash
flutter build apk --release
```

**In a browser:**

```bash
flutter run -d web-server --web-port 8080
```

Then open http://localhost:8080 in Chrome. Use this and not `flutter run -d chrome`, because that one opens a
temporary Chrome profile that forgets all data when it closes. Keep the same port, because the browser saves
data per address.

## Tech stack

Flutter 3.50 (Material 3), Dart 3.14, SQLite (`sqflite`), `provider`, `flutter_local_notifications` with `timezone`,
`lucide_icons_flutter`, and the Inter font (bundled, so the app needs no internet).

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
test/                    Unit, database and screen tests
tool/                    Checks that run the real APK on an Android emulator
```

## Tests

```bash
flutter test
```

34 tests: 13 for the logic (planner rules, reminder dates, shopping amounts, form checks), 10 for the database and 11
for the screens (empty and error screens, clear plan, swap and undo, copy list, unsaved changes).

After every push GitHub Actions builds the APK, installs it on Android 14 emulators (Pixel 7) and runs:

- `tool/android_check.py`: plan, add, edit, search and delete a dish, restart in airplane mode, notification denied,
  allowed and tapped, clear plan, delete all data.
- `tool/reminder_check.py`: restarts the phone and waits for the real weekly reminder.

## Known limitations

- Prices and calories of the sample dishes are estimates. Edit them to match your shop.
- There is no cloud backup, so uninstalling the app deletes the data.
- The APK is signed with a test key, so a newer build may not install over an older one.
- Android may show the weekly reminder some minutes late to save battery.
- In a browser the weekly reminder only works while the app is open.
- Tested on an Android 14 emulator and in Chrome, not on a real phone yet. There is no iPhone version.
- English only, and no dark mode.

## Screens

Week (start), Make a plan, My dishes, Dish detail, Add / edit dish, Shopping list, Settings.
Screenshots are in [docs/screenshots](docs/screenshots). Reports are in [docs](docs).
