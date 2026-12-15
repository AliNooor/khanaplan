import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_theme.dart';

/// Pill-shaped chip with an optional count.
/// Selected chip is Ink with white text; [accent] chips are light blue tags.
/// Interactive chips keep a 48 dp tall touch area.
/// Used on My dishes (filters), Make a plan (foods to avoid),
/// Add / edit dish (ingredients) and Dish detail (tags).
class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    this.count,
    this.icon,
    this.selected = false,
    this.accent = false,
    this.onTap,
    this.onDelete,
  });

  final String label;
  final int? count;
  final IconData? icon;
  final bool selected;
  final bool accent;
  final VoidCallback? onTap;

  /// When set, the chip shows an x and tapping it removes the chip.
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color fg;
    if (selected) {
      bg = AppColors.ink;
      fg = Colors.white;
    } else if (accent) {
      bg = AppColors.accentSoft;
      fg = AppColors.primary;
    } else {
      bg = AppColors.surface;
      fg = AppColors.ink;
    }

    final pill = Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: ShapeDecoration(
        color: bg,
        shape: StadiumBorder(
          side: selected || accent ? BorderSide.none : const BorderSide(color: AppColors.border),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: fg),
            const SizedBox(width: 6),
          ],
          Text(label, style: AppText.label.copyWith(fontSize: 14, color: fg)),
          if (count != null) ...[
            const SizedBox(width: 6),
            Text(
              '$count',
              style: AppText.label.copyWith(
                fontSize: 14,
                color: selected ? Colors.white70 : AppColors.gray,
              ),
            ),
          ],
          if (onDelete != null) ...[
            const SizedBox(width: 6),
            Icon(LucideIcons.x, size: 14, color: fg),
          ],
        ],
      ),
    );

    final action = onDelete ?? onTap;
    if (action == null) return pill; // Plain tag, not a button.

    return Semantics(
      container: true, // Own area for screen readers, not the whole row around it
      button: true,
      label: onDelete != null ? 'Remove $label' : (count == null ? label : '$label $count'),
      selected: selected,
      child: InkWell(
        onTap: action,
        customBorder: const StadiumBorder(),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.touch),
          // The label above is read out, so the text inside is not read twice.
          child: Center(widthFactor: 1, child: ExcludeSemantics(child: pill)),
        ),
      ),
    );
  }
}
