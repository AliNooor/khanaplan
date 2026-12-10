# KhanaPlan

A phone app that plans a week of healthy Pakistani home meals inside your grocery budget.

- **Course:** Mobile Application Development
- **Group:** Solo. Ali Noor Awan (B24S0790CS044)
- **Stage:** Assignment 2, user interface and navigation. Every screen uses dummy (hard-coded) data, and nothing is saved yet. SQLite storage and the planner come in Assignment 3.

## Tech stack

Flutter 3.50 (Material 3), Dart 3.14, `lucide_icons_flutter` (Lucide icons), `google_fonts` (Inter font).
Planned for Assignment 3: SQLite (`sqflite`) and `flutter_local_notifications`.

## How to run

1. Install Flutter (stable): https://docs.flutter.dev/get-started/install
2. Clone and run:

```bash
git clone https://github.com/AliNooor/khanaplan.git
cd khanaplan
flutter pub get
flutter run            # Android emulator or phone (Pixel 7, API 34 used in testing)
flutter run -d chrome  # or run it in a browser
```

Run the tests with `flutter test`.

## Screens built (7)

| # | Screen | Type | How to reach it |
|---|--------|------|-----------------|
| 1 | Week (start screen) | Tab 1 | Opens on app start |
| 2 | Make a plan | Form, pushed | Week → **Make new plan**, or the reminder notification |
| 3 | My dishes | List, tab 2 | Bottom tab bar |
| 4 | Dish detail | Detail, pushed | My dishes → tap a dish |
| 5 | Add / edit dish | Form, pushed | My dishes → **+**, or Dish detail → pencil |
| 6 | Shopping list | Tab 3 | Bottom tab bar |
| 7 | Settings | Tab 4 | Bottom tab bar, or the bell on Week |

Extra UI states: swap-a-meal bottom sheet (Week), sort sheet (My dishes), delete confirm dialog,
form error messages, and an empty state when a search finds no dish.

## Navigation

- **Bottom tab bar** for the 4 main places (Week, Dishes, Shopping, Settings). Each tab keeps its state.
- **Stack navigation** for Make a plan, Dish detail and Add / edit dish. They all have the same back (or close) button in the top left.
- Android back on any tab other than Week returns to Week first.
- All routes are in `lib/app_router.dart`.

## Code structure

```
lib/
  main.dart              App start, theme, routes
  app_router.dart        Named routes for the pushed screens
  theme/app_theme.dart   Style guide: colors, Inter text styles, spacing, sizes
  models/                Dish, Ingredient, DayPlan, ShoppingItem
  data/mock_data.dart    22 sample dishes, this week's plan, shopping list
  utils/format.dart      Rupee formatting (Rs 7,500)
  screens/               The 7 screens and the tab shell
  widgets/               Shared components (see below)
test/                    Unit tests for the sample data and formatting
```

## Reusable components (`lib/widgets/`)

| Component | Used on |
|-----------|---------|
| `AppCard`: white card, 20 dp corners | All screens |
| `PillButton`: main 54 dp pill button | Week, Make a plan, Add / edit dish, Settings, empty states |
| `CircleIconButton`: 48 dp round icon button | Week, Make a plan, Dish detail, top bar |
| `AppChip`: pill chip with a count | My dishes, Make a plan, Add / edit dish, Dish detail |
| `DishTile`: dish row with icon, info and price | Week, My dishes, swap sheet |
| `LabeledField`: text field with label and error | Make a plan, Add / edit dish |
| `KpTopBar`: top bar for pushed screens | Make a plan, Dish detail, Add / edit dish |
| `SegmentedPills`: pick one option | Make a plan (goal), Add / edit dish (meal type) |
| `StatTile`: big number and label | Dish detail, Shopping list |
| `EmptyState`: nothing-to-show message | My dishes, Shopping list |
| `SettingsTile`, `SectionLabel`, dialogs | Settings, forms, delete confirm |

## Style guide

Primary blue `#065EE3`, accent `#9BBFF3`, ink `#2D2D2D`, background `#F4F5F7`, red `#E5484D` (delete and over budget only).
Inter font (26 / 20 / 16 / 15 / 13 sp). Lucide icons at 24 dp. 8 dp spacing grid with 18 dp screen margins.
Every touch target is at least 48 x 48 dp. All of these values are in `lib/theme/app_theme.dart`.

## Branches

Work is done on feature branches and merged into `main`:
`feature/theme-and-widgets`, `feature/week-and-plan-screens`, `feature/dish-screens`,
`feature/shopping-and-settings`, `feature/navigation`, `fix/build-and-ui-polish`.

## Screenshots

One per screen, in [docs/screenshots](docs/screenshots) (taken at 360 x 740 dp).
