import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../app_router.dart';
import '../models/dish.dart';
import '../models/plan.dart';
import '../services/planner.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/app_card.dart';
import '../widgets/circle_icon_button.dart';
import '../widgets/dialogs.dart';
import '../widgets/dish_tile.dart';
import '../widgets/empty_state.dart';
import '../widgets/notice_card.dart';
import '../widgets/pill_button.dart';

/// Tab 1 and start screen: the saved plan, money used and the day's meals.
class WeekScreen extends StatefulWidget {
  const WeekScreen({super.key, required this.onOpenReminder});

  /// Bell button: switches to the Settings tab (reminder settings).
  final VoidCallback onOpenReminder;

  @override
  State<WeekScreen> createState() => _WeekScreenState();
}

class _WeekScreenState extends State<WeekScreen> {
  int? _planId;
  int _selectedDay = 0;

  /// A new plan opens on today, or on Monday when the week has not started.
  void _selectDayFor(WeekPlan plan) {
    if (plan.id == _planId) return;
    _planId = plan.id;
    final now = DateTime.now();
    final today = plan.days.indexWhere((d) => DateUtils.isSameDay(d.date, now));
    _selectedDay = today < 0 ? 0 : today;
  }

  void _openMakePlan() => Navigator.of(context).pushNamed(AppRoutes.makePlan);

  Future<void> _clearPlan() async {
    final state = context.read<AppState>();
    final ok = await showConfirmDialog(
      context,
      title: 'Clear this plan?',
      message: 'The week plan and its shopping list are removed. Your dishes and settings stay.',
      confirmLabel: 'Clear plan',
    );
    if (!ok || !mounted) return;
    if (await tryAction(context, state.clearPlan) && mounted) showAppSnack(context, 'Plan cleared');
  }

  /// Things in the saved plan that need the user's attention.
  List<Widget> _notices(AppState state, WeekPlan plan) {
    final empty = plan.days.length * MealType.values.length - plan.mealCount;
    final avoided = state.avoidedMeals;
    String meals(int count) => count == 1 ? '1 meal' : '$count meals';
    return [
      if (plan.isOver(DateTime.now()))
        const NoticeCard('This week is over. Make a new plan for the coming days.')
      else ...[
        if (empty > 0)
          NoticeCard('${meals(empty)} in this week ${empty == 1 ? 'is' : 'are'} empty. Tap to choose a dish.'),
        if (avoided > 0)
          NoticeCard('${meals(avoided)} ${avoided == 1 ? 'has' : 'have'} a food you avoid. Swap, or make a new plan.'),
      ],
    ];
  }

  Future<void> _swapMeal(MealType type, Dish? current) async {
    final state = context.read<AppState>();
    final picked = await showModalBottomSheet<Dish>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _SwapSheet(
        type: type,
        current: current,
        options: state.swapOptions(type, current),
        familySize: state.settings.familySize,
      ),
    );
    if (!mounted || picked == null) return;
    final day = _selectedDay;
    final planId = state.plan?.id;
    final saved = await tryAction(context, () => state.setMeal(day, picked));
    if (!mounted || !saved) return;
    showAppSnack(
      context,
      current == null ? '${picked.name} added' : '${current.name} swapped for ${picked.name}',
      action: current == null
          ? null
          : SnackBarAction(
              label: 'Undo',
              textColor: AppColors.accent,
              onPressed: () {
                // The plan or the dish may be gone by the time Undo is tapped.
                if (!mounted || state.plan?.id != planId || state.dishById(current.id!) == null) return;
                tryAction(context, () => state.setMeal(day, current));
              },
            ),
    );
  }

  String _weekTitle(DateTime weekStart) {
    final thisWeek = planWeekStart(DateTime.now().subtract(Duration(days: DateTime.now().weekday - 1)));
    if (DateUtils.isSameDay(weekStart, thisWeek)) return 'This week ';
    return weekStart.isAfter(thisWeek) ? 'Next week ' : 'Last plan ';
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final plan = state.plan;
    if (plan != null) _selectDayFor(plan);

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 12, AppSpacing.screen, 0),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Salam', style: AppText.caption),
                      const SizedBox(height: 2),
                      // One line also for "28 Dec–3 Jan": the text gets a bit smaller.
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text.rich(
                          TextSpan(
                            text: plan == null ? 'This week' : _weekTitle(plan.weekStart),
                            children: [
                              if (plan != null)
                                TextSpan(
                                  text: formatWeek(plan.weekStart),
                                  style: AppText.h1.copyWith(color: AppColors.gray, fontWeight: FontWeight.w400),
                                ),
                            ],
                          ),
                          style: AppText.h1,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                CircleIconButton(
                  icon: LucideIcons.bell,
                  tooltip: 'Reminder settings',
                  onPressed: widget.onOpenReminder,
                ),
              ],
            ),
          ),
          Expanded(
            child: plan == null && state.dishes.isEmpty
                ? EmptyState(
                    icon: LucideIcons.utensils,
                    title: 'No dishes saved',
                    message:
                        'A plan is made from your dishes. Load the 30 sample dishes, or add your own on the Dishes tab.',
                    actionLabel: 'Load sample dishes',
                    onAction: () => tryAction(context, state.loadSampleDishes),
                  )
                : plan == null
                    ? EmptyState(
                        icon: LucideIcons.calendarPlus,
                        title: 'No plan yet',
                        message: 'Set your budget and KhanaPlan picks 21 meals from your saved dishes.',
                        actionLabel: 'Make a plan',
                        onAction: _openMakePlan,
                      )
                    : _buildPlan(state, plan),
          ),
        ],
      ),
    );
  }

  Widget _buildPlan(AppState state, WeekPlan plan) {
    final day = plan.days[_selectedDay];
    final family = state.settings.familySize;
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.md, AppSpacing.screen, AppSpacing.lg),
      children: [
        _BudgetCard(
          used: state.planCost,
          budget: state.settings.weeklyBudget,
          familySize: family,
          mealCount: plan.mealCount,
          averageCalories: plan.averageCalories,
        ),
        for (final notice in _notices(state, plan)) ...[const SizedBox(height: AppSpacing.cardGap), notice],
        const SizedBox(height: AppSpacing.md),
        _DayChips(
          days: plan.days,
          selected: _selectedDay,
          onSelected: (i) => setState(() => _selectedDay = i),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Text.rich(
                TextSpan(
                  text: day.name,
                  children: [
                    if (DateUtils.isSameDay(day.date, DateTime.now()))
                      TextSpan(
                          text: ' today',
                          style: AppText.h2.copyWith(color: AppColors.gray, fontWeight: FontWeight.w400)),
                  ],
                ),
                style: AppText.h2,
              ),
            ),
            Text('${groupThousands(day.calories)} kcal · ${day.protein} g protein', style: AppText.caption),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final MapEntry(key: type, value: dish) in day.meals.entries) ...[
          if (dish == null)
            _EmptyMeal(type: type, onTap: () => _swapMeal(type, null))
          else
            DishTile(
              dish: dish,
              subtitle: '${type.label} · ${dish.calories} kcal',
              price: formatRs(dish.price * family),
              onTap: () => Navigator.of(context).pushNamed(AppRoutes.dishDetail, arguments: dish.id),
              trailing: CircleIconButton(
                icon: LucideIcons.arrowLeftRight,
                tooltip: 'Swap ${type.label.toLowerCase()}',
                background: AppColors.background,
                color: AppColors.primary,
                onPressed: () => _swapMeal(type, dish),
              ),
            ),
          const SizedBox(height: AppSpacing.cardGap),
        ],
        const SizedBox(height: AppSpacing.sm),
        PillButton(label: 'Make new plan', icon: LucideIcons.sparkles, onPressed: _openMakePlan),
        const SizedBox(height: AppSpacing.sm),
        PillButton(
          label: 'Clear this plan',
          icon: LucideIcons.trash2,
          variant: PillVariant.outline,
          onPressed: _clearPlan,
        ),
      ],
    );
  }
}

/// Shown when the planned dish was deleted: tap to choose another one.
class _EmptyMeal extends StatelessWidget {
  const _EmptyMeal({required this.type, required this.onTap});

  final MealType type;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.touch),
        child: Row(
          children: [
            MealAvatar(type: type),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('No ${type.label.toLowerCase()}', style: AppText.label.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text('Tap to choose a dish', style: AppText.caption),
                ],
              ),
            ),
            const Icon(LucideIcons.plus, color: AppColors.primary),
          ],
        ),
      ),
    );
  }
}

class _BudgetCard extends StatelessWidget {
  const _BudgetCard({
    required this.used,
    required this.budget,
    required this.familySize,
    required this.mealCount,
    required this.averageCalories,
  });

  final int used;
  final int budget;
  final int familySize;
  final int mealCount;
  final int averageCalories;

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
              _WhitePill(icon: LucideIcons.users, text: 'Family of $familySize'),
              const Spacer(),
              _WhitePill(text: '$mealCount meals'),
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
                ? '${formatRs(used - budget)} over budget. Swap a meal or make a new plan.'
                : '${formatRs(budget - used)} left · about ${groupThousands(averageCalories)} kcal a day each',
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

  final List<DayPlan> days;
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
                            '${days[i].date.day}',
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
  const _SwapSheet({required this.type, required this.current, required this.options, required this.familySize});

  final MealType type;
  final Dish? current; // null when the meal is empty
  final List<Dish> options;
  final int familySize;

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
              Text('${current == null ? 'Choose' : 'Swap'} ${type.label.toLowerCase()}', style: AppText.h2),
              const SizedBox(height: 4),
              Text(
                options.isEmpty
                    ? 'No other dish fits. Add a ${type.label.toLowerCase()} dish first.'
                    : current == null
                        ? 'Price is for your whole family'
                        : 'Now: ${current!.fullName}',
                style: AppText.caption,
              ),
              const SizedBox(height: AppSpacing.md),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: options.length,
                  separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.cardGap),
                  itemBuilder: (context, i) {
                    final dish = options[i];
                    final diff = (dish.price - (current?.price ?? 0)) * familySize;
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
