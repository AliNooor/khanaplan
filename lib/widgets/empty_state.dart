import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'pill_button.dart';

/// Friendly message shown when a list has nothing to show.
/// Used on My dishes (no search results) and Shopping list (no items).
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(color: AppColors.accentSoft, shape: BoxShape.circle),
              child: Icon(icon, size: 32, color: AppColors.primary),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(title, style: AppText.h2, textAlign: TextAlign.center),
            const SizedBox(height: 6),
            Text(
              message,
              style: AppText.body.copyWith(color: AppColors.gray),
              textAlign: TextAlign.center,
            ),
            if (actionLabel != null) ...[
              const SizedBox(height: AppSpacing.md),
              PillButton(
                label: actionLabel!,
                onPressed: onAction,
                variant: PillVariant.outline,
                expand: false,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
