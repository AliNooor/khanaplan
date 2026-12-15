import 'package:flutter/material.dart';

import 'models/dish.dart';
import 'screens/dish_detail_screen.dart';
import 'screens/dish_form_screen.dart';
import 'screens/home_shell.dart';
import 'screens/make_plan_screen.dart';

/// All named routes in one place. Tabs live inside [HomeShell];
/// the other 3 screens are pushed on top (stack) and have a back button.
class AppRoutes {
  AppRoutes._();

  static const home = '/'; // Start screen: Week tab
  static const makePlan = '/make-plan';
  static const dishDetail = '/dish'; // Dish id argument
  static const dishForm = '/dish/form'; // Add (no argument) or Edit (Dish argument)

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case makePlan:
        return MaterialPageRoute<void>(settings: settings, builder: (_) => const MakePlanScreen());
      case dishDetail:
        final id = settings.arguments as int;
        return MaterialPageRoute<void>(settings: settings, builder: (_) => DishDetailScreen(dishId: id));
      case dishForm:
        final dish = settings.arguments as Dish?;
        return MaterialPageRoute<void>(
          settings: settings,
          fullscreenDialog: true,
          builder: (_) => DishFormScreen(dish: dish),
        );
      case home:
      default:
        return MaterialPageRoute<void>(settings: settings, builder: (_) => const HomeShell());
    }
  }
}
