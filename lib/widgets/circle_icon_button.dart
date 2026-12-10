import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Round icon button, 48 x 48 dp (white circle, or blue when [filled]).
/// Used for back, close, bell, edit, delete, swap and the family stepper.
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    this.filled = false,
    this.color,
    this.background,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String tooltip;
  final bool filled;
  final Color? color;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final bg = background ?? (filled ? AppColors.primary : AppColors.surface);
    final fg = color ?? (filled ? Colors.white : AppColors.ink);
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      icon: Icon(icon, size: 20),
      style: IconButton.styleFrom(
        backgroundColor: bg,
        foregroundColor: fg,
        disabledBackgroundColor: AppColors.surface,
        disabledForegroundColor: AppColors.border,
        fixedSize: const Size.square(AppSizes.touch),
        minimumSize: const Size.square(AppSizes.touch),
        shape: const CircleBorder(),
      ),
    );
  }
}
