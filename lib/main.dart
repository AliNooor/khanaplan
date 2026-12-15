import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'app_router.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false; // Inter is bundled, so no internet is needed
  runApp(KhanaPlanApp(state: AppState()));
}

class KhanaPlanApp extends StatefulWidget {
  const KhanaPlanApp({super.key, required this.state});

  final AppState state;

  @override
  State<KhanaPlanApp> createState() => _KhanaPlanAppState();
}

class _KhanaPlanAppState extends State<KhanaPlanApp> {
  final _navigator = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    await widget.state.load();
    await widget.state.reminders.init(onTap: _openMakePlan);
    await widget.state.restoreReminder();
  }

  /// Tapping the phone notification opens Make a plan on top of the tabs.
  void _openMakePlan() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _navigator.currentState?.pushNamedAndRemoveUntil(AppRoutes.makePlan, (route) => route.isFirst);
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: widget.state,
      child: MaterialApp(
        title: 'KhanaPlan',
        debugShowCheckedModeBanner: false,
        navigatorKey: _navigator,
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
      ),
    );
  }
}
