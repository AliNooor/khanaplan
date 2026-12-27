import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../app_router.dart';
import '../models/plan.dart';
import '../services/shopping_builder.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/app_card.dart';
import '../widgets/circle_icon_button.dart';
import '../widgets/dialogs.dart';
import '../widgets/empty_state.dart';
import '../widgets/stat_tile.dart';

/// Tab 3: shopping list made from the plan. The user ticks items in the market.
class ShoppingScreen extends StatelessWidget {
  const ShoppingScreen({super.key});

  Future<void> _copy(BuildContext context, List<ShoppingGroup> groups) async {
    final copied = await tryAction(
      context,
      () => Clipboard.setData(ClipboardData(text: shoppingListText(groups))),
      error: 'Could not copy the list.',
    );
    if (copied && context.mounted) showAppSnack(context, 'List copied. You can paste it in WhatsApp.');
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final groups = state.shoppingList;
    final all = groups.expand((g) => g.items).toList();
    final bought = all.where((i) => i.bought).length;

    return SafeArea(
      child: all.isEmpty
          ? EmptyState(
              icon: LucideIcons.shoppingBasket,
              title: 'No shopping list yet',
              message: state.plan == null
                  ? 'Your list is made from your week plan. Make a plan first.'
                  : 'Your plan has no meals. Choose dishes on the Week tab, or make a new plan.',
              actionLabel: 'Make a plan',
              onAction: () => Navigator.of(context).pushNamed(AppRoutes.makePlan),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 12, AppSpacing.screen, AppSpacing.lg),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          text: 'Shopping ',
                          children: [
                            TextSpan(
                              text: 'list',
                              style: AppText.h1.copyWith(color: AppColors.gray, fontWeight: FontWeight.w400),
                            ),
                          ],
                        ),
                        style: AppText.h1,
                      ),
                    ),
                    CircleIconButton(
                      icon: LucideIcons.copy,
                      tooltip: 'Copy list',
                      onPressed: bought == all.length ? null : () => _copy(context, groups),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(child: StatTile(value: formatRs(state.planCost), label: 'Week total', highlight: true)),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: StatTile(value: '${all.length}', label: 'Items to buy')),
                  ],
                ),
                const SizedBox(height: AppSpacing.cardGap),
                AppCard(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.xs, AppSpacing.md),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              bought == all.length ? 'Everything is bought' : '$bought of ${all.length} bought',
                              style: AppText.label,
                            ),
                          ),
                          TextButton(
                            onPressed: bought == 0 ? null : () => tryAction(context, state.clearBought),
                            style: TextButton.styleFrom(minimumSize: const Size(AppSizes.touch, AppSizes.touch)),
                            child: const Text('Clear ticks'),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: bought / all.length,
                            minHeight: 8,
                            color: AppColors.primary,
                            backgroundColor: AppColors.accentSoft,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                for (final group in groups) ...[
                  const SizedBox(height: AppSpacing.cardGap),
                  AppCard(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.md, 12, AppSpacing.md, AppSpacing.xs),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(group.name, style: AppText.label.copyWith(fontWeight: FontWeight.w600)),
                            ),
                            Text('${group.items.length}', style: AppText.caption),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        for (final item in group.items)
                          _ItemRow(
                            item: item,
                            onChanged: (value) => tryAction(context, () => state.setBought(item, bought: value)),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({required this.item, required this.onChanged});

  final ShoppingItem item;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final done = item.bought;
    return Semantics(
      checked: done,
      label: item.name,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => onChanged(!done),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.touch),
          child: Row(
            children: [
              ExcludeSemantics(
                child: Checkbox(value: done, onChanged: (v) => onChanged(v ?? false)),
              ),
              Expanded(
                child: Text(
                  item.name,
                  style: AppText.body.copyWith(
                    color: done ? AppColors.gray : AppColors.ink,
                    decoration: done ? TextDecoration.lineThrough : null,
                  ),
                ),
              ),
              Text(item.quantity, style: AppText.caption.copyWith(fontSize: 14)),
            ],
          ),
        ),
      ),
    );
  }
}
