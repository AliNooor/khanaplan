import 'package:flutter/material.dart';

import '../models/dish.dart';
import '../theme/app_theme.dart';
import 'app_card.dart';

/// Card row for one dish: meal icon, name, a small line of info and the price.
/// Used on Week (today's meals), My dishes (list) and the Swap meal sheet.
class DishTile extends StatelessWidget {
  const DishTile({
    super.key,
    required this.dish,
    required this.subtitle,
    required this.price,
    this.trailing,
    this.onTap,
  });

  final Dish dish;
  final String subtitle;
  final String price;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.touch),
        child: Row(
          children: [
            MealAvatar(type: dish.mealType),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    dish.fullName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.label.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.caption,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(price, style: AppText.price),
            if (trailing != null) ...[
              const SizedBox(width: AppSpacing.xs),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}

/// Small round icon that shows the meal type.
class MealAvatar extends StatelessWidget {
  const MealAvatar({super.key, required this.type, this.size = 44});

  final MealType type;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(color: AppColors.accentSoft, shape: BoxShape.circle),
      child: Icon(type.icon, size: size * 0.45, color: AppColors.primary),
    );
  }
}
