import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../app_router.dart';
import '../data/mock_data.dart';
import '../models/dish.dart';
import '../models/plan.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/circle_icon_button.dart';
import '../widgets/dialogs.dart';
import '../widgets/dish_tile.dart';
import '../widgets/pill_button.dart';

/// Tab 1 and start screen: this week's plan, money used and the day's meals.
class WeekScreen extends StatefulWidget {
  const WeekScreen({super.key, required this.onOpenReminder});

  /// Bell button: switches to the Settings tab (reminder settings).
  final VoidCallback onOpenReminder;

  @override
  State<WeekScreen> createState() => _WeekScreenState();
}

class _WeekScreenState extends State<WeekScreen> {
  final List<DayPlan> _plan = MockData.weekPlan();
  int _selectedDay = MockData.todayIndex;

  Future<void> _openMakePlan() async {
    final created = await Navigator.of(context).pushNamed(AppRoutes.makePlan);
    if (!mounted || created != true) return;
    setState(() => _selectedDay = 0);
    showAppSnack(context, 'New week planned: 21 meals inside your budget');
  }

  Future<void> _swapMeal(int mealIndex) async {
    final current = _plan[_selectedDay].meals[mealIndex];
    final options = MockData.dishes
        .where((d) => d.mealType == current.mealType && d.id != current.id)
        .toList();

    final picked = await showModalBottomSheet<Dish>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _SwapSheet(current: current, options: options),
    );
    if (!mounted || picked == null) return;
    setState(() => _plan[_selectedDay].meals[mealIndex] = picked);
    showAppSnack(context, '${current.name} swapped for ${picked.name}');
  }

  @override
  Widget build(BuildContext context) {
    final day = _plan[_selectedDay];
    final used = MockData.planTotal(_plan);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 12, AppSpacing.screen, AppSpacing.lg),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Salam, ${MockData.userName}', style: AppText.caption),
                    const SizedBox(height: 2),
                    Text.rich(
                      TextSpan(
                        text: 'This week ',
                        children: [
                          TextSpan(
                            text: MockData.weekLabel,
                            style: AppText.h1.copyWith(color: AppColors.gray, fontWeight: FontWeight.w400),
                          ),
                        ],
                      ),
                      style: AppText.h1,
                    ),
                  ],
                ),
              ),
              CircleIconButton(
                icon: LucideIcons.bell,
                tooltip: 'Reminder settings',
                onPressed: widget.onOpenReminder,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          _BudgetCard(used: used, budget: MockData.weeklyBudget),
          const SizedBox(height: AppSpacing.md),
          _DayChips(
            days: MockData.days,
            selected: _selectedDay,
            onSelected: (i) => setState(() => _selectedDay = i),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(child: Text(day.day.name, style: AppText.h2)),
              Text(
                '${groupThousands(day.calories)} kcal · ${day.protein} g protein',
                style: AppText.caption,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          for (var i = 0; i < day.meals.length; i++) ...[
            DishTile(
              dish: day.meals[i],
              subtitle: '${day.meals[i].mealType.label} · ${day.meals[i].calories} kcal',
              price: formatRs(day.meals[i].price * MockData.familySize),
              trailing: CircleIconButton(
                icon: LucideIcons.arrowLeftRight,
                tooltip: 'Swap ${day.meals[i].mealType.label.toLowerCase()}',
                background: AppColors.background,
                color: AppColors.primary,
                onPressed: () => _swapMeal(i),
              ),
            ),
            const SizedBox(height: AppSpacing.cardGap),
          ],
          const SizedBox(height: AppSpacing.sm),
          PillButton(
            label: 'Make new plan',
            icon: LucideIcons.sparkles,
            onPressed: _openMakePlan,
          ),
        ],
      ),
    );
  }
}

class _BudgetCard extends StatelessWidget {
  const _BudgetCard({required this.used, required this.budget});

  final int used;
  final int budget;

  @override
  Widget build(BuildContext context) {
    final over = used > budget;
    final white = AppText.caption.copyWith(color: Colors.white);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: over ? AppColors.danger : AppColors.primary,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _WhitePill(icon: LucideIcons.users, text: 'Family of ${MockData.familySize}'),
              const Spacer(),
              const _WhitePill(text: '21 meals'),
            ],
          ),
          const SizedBox(height: 12),
          Text.rich(
            TextSpan(
              text: formatRs(used),
              style: AppText.bigNumber,
              children: [
                TextSpan(
                  text: ' / ${formatRs(budget)}',
                  style: AppText.label.copyWith(color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: (used / budget).clamp(0, 1).toDouble(),
              minHeight: 8,
              color: Colors.white,
              backgroundColor: Colors.white24,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            over
                ? '${formatRs(used - budget)} over budget.'
                : '${formatRs(budget - used)} left. All rules met.',
            style: white,
          ),
        ],
      ),
    );
  }
}

class _WhitePill extends StatelessWidget {
  const _WhitePill({this.icon, required this.text});

  final IconData? icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: const ShapeDecoration(color: Colors.white24, shape: StadiumBorder()),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: Colors.white),
            const SizedBox(width: 6),
          ],
          Text(text, style: AppText.caption.copyWith(color: Colors.white, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

class _DayChips extends StatelessWidget {
  const _DayChips({required this.days, required this.selected, required this.onSelected});

  final List<DayInfo> days;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < days.length; i++)
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: i == days.length - 1 ? 0 : 6),
              child: Semantics(
                button: true,
                selected: i == selected,
                label: days[i].name,
                child: Material(
                  color: i == selected ? AppColors.ink : AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.tile),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppRadius.tile),
                    onTap: () => onSelected(i),
                    child: SizedBox(
                      height: 60,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            days[i].letter,
                            style: AppText.caption.copyWith(
                              fontSize: 12,
                              color: i == selected ? Colors.white70 : AppColors.gray,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${days[i].date}',
                            style: AppText.label.copyWith(
                              fontWeight: FontWeight.w600,
                              color: i == selected ? Colors.white : AppColors.ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Small bottom sheet to change one meal for another dish of the same type.
class _SwapSheet extends StatelessWidget {
  const _SwapSheet({required this.current, required this.options});

  final Dish current;
  final List<Dish> options;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.7),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 0, AppSpacing.screen, AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Swap ${current.mealType.label.toLowerCase()}', style: AppText.h2),
              const SizedBox(height: 4),
              Text('Now: ${current.fullName}', style: AppText.caption),
              const SizedBox(height: AppSpacing.md),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: options.length,
                  separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.cardGap),
                  itemBuilder: (context, i) {
                    final dish = options[i];
                    final diff = (dish.price - current.price) * MockData.familySize;
                    return DishTile(
                      dish: dish,
                      subtitle: '${dish.calories} kcal · ${dish.protein} g protein',
                      price: diff == 0 ? 'Same' : '${diff > 0 ? '+' : '-'}${formatRs(diff.abs())}',
                      onTap: () => Navigator.of(context).pop(dish),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
