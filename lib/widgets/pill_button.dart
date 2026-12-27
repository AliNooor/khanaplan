import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

enum PillVariant { primary, outline, danger }

/// Main action button: full pill, 54 dp tall.
/// Used on Week, Make a plan, Add / edit dish, Settings and empty states.
class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = PillVariant.primary,
    this.expand = true,
    this.busy = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final PillVariant variant;
  final bool expand;

  /// Shows a small spinner and ignores taps while the app is working.
  final bool busy;

  @override
  Widget build(BuildContext context) {
    // Text color comes from the button's foregroundColor.
    final text = Text(label, maxLines: 1, overflow: TextOverflow.ellipsis);
    final onPressed = busy ? null : this.onPressed;
    final iconWidget = busy
        ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2.5))
        : icon == null
            ? null
            : Icon(icon, size: 20);

    final Widget button;
    if (variant == PillVariant.outline) {
      final style = OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        backgroundColor: AppColors.surface,
        side: const BorderSide(color: AppColors.border),
        textStyle: AppText.label,
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        minimumSize: const Size(AppSizes.touch, AppSizes.button),
      );
      button = iconWidget == null
          ? OutlinedButton(onPressed: onPressed, style: style, child: text)
          : OutlinedButton.icon(onPressed: onPressed, style: style, icon: iconWidget, label: text);
    } else {
      final style = FilledButton.styleFrom(
        backgroundColor: variant == PillVariant.danger ? AppColors.danger : AppColors.primary,
        foregroundColor: Colors.white,
        textStyle: AppText.label,
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        minimumSize: const Size(AppSizes.touch, AppSizes.button),
      );
      button = iconWidget == null
          ? FilledButton(onPressed: onPressed, style: style, child: text)
          : FilledButton.icon(onPressed: onPressed, style: style, icon: iconWidget, label: text);
    }

    return SizedBox(
      width: expand ? double.infinity : null,
      height: AppSizes.button,
      child: button,
    );
  }
}
