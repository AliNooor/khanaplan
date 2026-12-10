import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// KhanaPlan style guide (Assignment 1, section 4.3).
/// Every color, size and text style in the app comes from this file.

class AppColors {
  AppColors._();

  static const primary = Color(0xFF065EE3); // Primary blue
  static const accent = Color(0xFF9BBFF3); // Accent light blue
  static const accentSoft = Color(0xFFE6EFFC); // Light tint of the accent
  static const ink = Color(0xFF2D2D2D); // Main text and icons
  static const background = Color(0xFFF4F5F7); // Screen background
  static const surface = Color(0xFFFFFFFF); // Cards
  static const danger = Color(0xFFE5484D); // Delete and over-budget only
  static const gray = Color(0xFF6B6A70); // Small helper text
  static const border = Color(0xFFE3E4E8);
}

/// 8 dp grid.
class AppSpacing {
  AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double screen = 18; // Screen side margin
  static const double cardGap = 8; // Space between cards
}

class AppRadius {
  AppRadius._();

  static const double card = 20;
  static const double tile = 16;
  static const double field = 14;
}

class AppSizes {
  AppSizes._();

  static const double touch = 48; // Minimum touch target (NFR-04)
  static const double button = 54; // Main pill button height
  static const double icon = 24;
  static const double maxContentWidth = 600; // Tablets: keep lines readable
}

/// Typography: Inter. Numbers use tabular figures so prices line up.
class AppText {
  AppText._();

  static const _tabular = [FontFeature.tabularFigures()];

  static TextStyle get h1 => GoogleFonts.inter(
      fontSize: 26, fontWeight: FontWeight.w600, color: AppColors.ink, height: 1.2);

  static TextStyle get h2 => GoogleFonts.inter(
      fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.ink, height: 1.25);

  static TextStyle get body => GoogleFonts.inter(
      fontSize: 16, fontWeight: FontWeight.w400, color: AppColors.ink, height: 1.4);

  static TextStyle get label => GoogleFonts.inter(
      fontSize: 15, fontWeight: FontWeight.w500, color: AppColors.ink, height: 1.3);

  static TextStyle get caption => GoogleFonts.inter(
      fontSize: 13, fontWeight: FontWeight.w400, color: AppColors.gray, height: 1.35);

  static TextStyle get price => GoogleFonts.inter(
      fontSize: 15,
      fontWeight: FontWeight.w600,
      color: AppColors.ink,
      fontFeatures: _tabular);

  static TextStyle get bigNumber => GoogleFonts.inter(
      fontSize: 30,
      fontWeight: FontWeight.w700,
      color: Colors.white,
      fontFeatures: _tabular);
}

class AppTheme {
  AppTheme._();

  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        onPrimary: Colors.white,
        surface: AppColors.surface,
        onSurface: AppColors.ink,
        error: AppColors.danger,
      ),
      scaffoldBackgroundColor: AppColors.background,
    );

    OutlineInputBorder border(Color color, [double width = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.field),
          borderSide: BorderSide(color: color, width: width),
        );

    return base.copyWith(
      textTheme: GoogleFonts.interTextTheme(base.textTheme)
          .apply(bodyColor: AppColors.ink, displayColor: AppColors.ink),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: AppColors.ink,
        titleTextStyle: AppText.label.copyWith(fontWeight: FontWeight.w600, fontSize: 16),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.accentSoft,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return AppText.caption.copyWith(
            fontSize: 12,
            color: selected ? AppColors.primary : AppColors.gray,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: AppSizes.icon,
            color: selected ? AppColors.primary : AppColors.gray,
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: border(AppColors.border),
        enabledBorder: border(AppColors.border),
        focusedBorder: border(AppColors.primary, 1.5),
        errorBorder: border(AppColors.danger),
        focusedErrorBorder: border(AppColors.danger, 1.5),
        hintStyle: AppText.body.copyWith(color: AppColors.gray),
        errorStyle: AppText.caption.copyWith(color: AppColors.danger),
        prefixIconColor: AppColors.gray,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.ink,
        contentTextStyle: AppText.body.copyWith(color: Colors.white, fontSize: 15),
        actionTextColor: AppColors.accent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.field)),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.border, thickness: 1, space: 1),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        shape: CircleBorder(),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        side: const BorderSide(color: AppColors.gray, width: 1.5),
      ),
    );
  }
}
