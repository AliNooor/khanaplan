import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_theme.dart';

/// One row inside a settings card: icon, title, value and a chevron.
class SettingsTile extends StatelessWidget {
  const SettingsTile({
    super.key,
    required this.icon,
    required this.title,
    this.value,
    this.onTap,
    this.trailing,
    this.danger = false,
    this.enabled = true,
  });

  final IconData icon;
  final String title;
  final String? value;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool danger;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final color = !enabled
        ? AppColors.gray.withValues(alpha: 0.5)
        : danger
            ? AppColors.danger
            : AppColors.ink;

    // Screen readers get each row as one item: title, value and switch together.
    return MergeSemantics(
      child: InkWell(
        onTap: enabled ? onTap : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
            child: Row(
              children: [
                Icon(icon, size: 22, color: color),
                const SizedBox(width: 14),
                Expanded(child: Text(title, style: AppText.body.copyWith(color: color))),
                if (value != null) ...[
                  const SizedBox(width: AppSpacing.sm),
                  // The title gets the space first; long values are cut with "...".
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 130),
                    child: Text(
                      value!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                      style: AppText.caption.copyWith(fontSize: 14),
                    ),
                  ),
                ],
                if (trailing != null)
                  trailing!
                else if (onTap != null) ...[
                  const SizedBox(width: AppSpacing.xs),
                  Icon(LucideIcons.chevronRight, size: 18, color: AppColors.gray.withValues(alpha: enabled ? 1 : 0.5)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
