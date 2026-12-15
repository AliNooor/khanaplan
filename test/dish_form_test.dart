import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:khanaplan/screens/dish_form_screen.dart';
import 'package:khanaplan/theme/app_theme.dart';

void main() {
  // Load the bundled fonts before the test, so none arrives late.
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    GoogleFonts.config.allowRuntimeFetching = false;
    for (final weight in [FontWeight.w400, FontWeight.w500, FontWeight.w600, FontWeight.w700]) {
      GoogleFonts.inter(fontWeight: weight);
    }
    await GoogleFonts.pendingFonts();
  });

  testWidgets('after form errors, Add still opens the ingredient box and adds it', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625; // Pixel 7
    addTearDown(tester.view.reset);
    final semantics = tester.ensureSemantics();

    await tester.pumpWidget(MaterialApp(theme: AppTheme.light, home: const DishFormScreen()));
    await tester.tap(find.text('Save dish'));
    await tester.pumpAndSettle();
    expect(find.text('Add at least 1 ingredient'), findsOneWidget);

    final boxes = find.byType(TextFormField);
    for (final (i, text) in ['Lauki chana', '48', '430', '15'].indexed) {
      await tester.enterText(boxes.at(i), text);
      await tester.pumpAndSettle();
    }
    // Screen readers must get the chip itself as the button, not the whole row.
    expect(tester.getSemantics(find.bySemanticsLabel('Add')).rect.width, lessThan(120));
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    expect(find.text('Add ingredient'), findsOneWidget);

    await tester.enterText(find.byType(TextField).last, 'Lauki 250 g');
    await tester.tap(find.widgetWithText(FilledButton, 'Add'));
    await tester.pumpAndSettle();
    expect(find.text('Lauki 250 g'), findsOneWidget);
    expect(find.text('Add at least 1 ingredient'), findsNothing);
    semantics.dispose();
  });
}
