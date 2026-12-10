import 'package:flutter/material.dart';

import 'app_router.dart';
import 'theme/app_theme.dart';

void main() => runApp(const KhanaPlanApp());

class KhanaPlanApp extends StatelessWidget {
  const KhanaPlanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KhanaPlan',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: AppRoutes.home,
      onGenerateRoute: AppRoutes.onGenerateRoute,
      // On tablets and wide windows the app keeps a readable width.
      builder: (context, child) => ColoredBox(
        color: AppColors.background,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
            child: child,
          ),
        ),
      ),
    );
  }
}
