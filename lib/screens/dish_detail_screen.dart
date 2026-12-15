import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../app_router.dart';
import '../models/dish.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/app_card.dart';
import '../widgets/app_chip.dart';
import '../widgets/circle_icon_button.dart';
import '../widgets/dialogs.dart';
import '../widgets/kp_top_bar.dart';
import '../widgets/stat_tile.dart';

/// Pushed screen: full info on one dish, with edit and delete.
class DishDetailScreen extends StatelessWidget {
  const DishDetailScreen({super.key, required this.dishId});

  final int dishId;

  Future<void> _delete(BuildContext context, Dish dish) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Delete this dish?',
      message: '${dish.fullName} will be removed from your dishes and from this week\'s plan.',
    );
    if (!ok || !context.mounted) return;
    final navigator = Navigator.of(context);
    final deleted = await tryAction(context, () => context.read<AppState>().deleteDish(dishId));
    if (!deleted || !context.mounted) return;
    showAppSnack(context, '${dish.name} deleted');
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final dish = state.dishById(dishId);
    if (dish == null) return const Scaffold(); // just deleted, the screen is closing
    final planned = state.plan?.wherePlanned(dishId) ?? const <String>[];

    return Scaffold(
      appBar: KpTopBar(
        actions: [
          CircleIconButton(
            icon: LucideIcons.pencil,
            tooltip: 'Edit dish',
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.dishForm, arguments: dish),
          ),
          CircleIconButton(
            icon: LucideIcons.trash2,
            tooltip: 'Delete dish',
            color: AppColors.danger,
            onPressed: () => _delete(context, dish),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 0, AppSpacing.screen, AppSpacing.lg),
        children: [
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              AppChip(label: dish.mealType.label, icon: dish.mealType.icon, accent: true),
              AppChip(
                label: dish.vegetarian ? 'Vegetarian' : 'Non-veg',
                icon: dish.vegetarian ? LucideIcons.leaf : LucideIcons.drumstick,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text.rich(
            TextSpan(
              text: dish.name,
              children: [
                if (dish.side != null)
                  TextSpan(
                    text: ' + ${dish.side}',
                    style: AppText.h1.copyWith(color: AppColors.gray, fontWeight: FontWeight.w400),
                  ),
              ],
            ),
            style: AppText.h1,
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(child: StatTile(value: formatRs(dish.price), label: 'per serving', highlight: true)),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: StatTile(value: '${dish.calories}', label: 'kcal')),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: StatTile(value: '${dish.protein} g', label: 'protein')),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(child: Text('Ingredients', style: AppText.label.copyWith(fontWeight: FontWeight.w600))),
                    Text('1 serving', style: AppText.caption),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                for (var i = 0; i < dish.ingredients.length; i++) ...[
                  if (i > 0) const Divider(),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        Expanded(child: Text(dish.ingredients[i].name, style: AppText.body)),
                        Text(dish.ingredients[i].amount, style: AppText.caption.copyWith(fontSize: 14)),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.cardGap),
          AppCard(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('In your week plan', style: AppText.label.copyWith(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 2),
                      Text(
                        planned.isEmpty ? 'Not in the plan' : planned.join(', '),
                        style: AppText.caption,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                AppChip(
                  label: planned.isEmpty ? '0 times' : '${planned.length} ${planned.length == 1 ? 'time' : 'times'}',
                  accent: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
