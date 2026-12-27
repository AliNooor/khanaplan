import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../models/dish.dart';
import '../models/home_settings.dart';
import '../services/planner.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../utils/validators.dart';
import '../widgets/app_card.dart';
import '../widgets/app_chip.dart';
import '../widgets/circle_icon_button.dart';
import '../widgets/dialogs.dart';
import '../widgets/kp_top_bar.dart';
import '../widgets/labeled_field.dart';
import '../widgets/pill_button.dart';
import '../widgets/section_label.dart';
import '../widgets/segmented_pills.dart';

/// Pushed screen: the user tells the app about their home, then the app
/// builds and saves the week. Home details are saved too.
class MakePlanScreen extends StatefulWidget {
  const MakePlanScreen({super.key});

  @override
  State<MakePlanScreen> createState() => _MakePlanScreenState();
}

class _MakePlanScreenState extends State<MakePlanScreen> {
  final _formKey = GlobalKey<FormState>();
  late final HomeSettings _start = context.read<AppState>().settings;
  late final _budget = TextEditingController(text: '${_start.weeklyBudget}');
  late int _familySize = _start.familySize;
  late Goal _goal = _start.goal;
  late bool _maxTwice = _start.maxTwice;
  late final List<String> _avoid = [..._start.avoidFoods];
  bool _busy = false;

  @override
  void dispose() {
    _budget.dispose();
    super.dispose();
  }

  Future<void> _addAvoid() async {
    final food = await showTextInputDialog(context, title: 'Food to avoid', hint: 'For example: Mutton');
    if (food == null || !mounted) return;
    if (_avoid.any((f) => f.toLowerCase() == food.toLowerCase())) return;
    setState(() => _avoid.add(food));
  }

  /// Saves the home details. Returns false when the form has an error.
  Future<bool> _saveDetails() async {
    if (!_formKey.currentState!.validate()) return false;
    final state = context.read<AppState>();
    return tryAction(
      context,
      () => state.saveSettings(state.settings.copyWith(
        weeklyBudget: int.parse(_budget.text),
        familySize: _familySize,
        goal: _goal,
        maxTwice: _maxTwice,
        avoidFoods: _avoid,
      )),
    );
  }

  Future<void> _saveOnly() async {
    if (!await _saveDetails() || !mounted) return;
    showAppSnack(context, 'Home details saved');
    Navigator.of(context).pop();
  }

  Future<void> _create() async {
    if (!await _saveDetails() || !mounted) return;
    setState(() => _busy = true);
    PlanResult? result;
    await tryAction(context, () async => result = await context.read<AppState>().createPlan());
    if (!mounted) return;
    setState(() => _busy = false);
    switch (result) {
      case PlanReady():
        // Shown before closing so the message stays on the Week screen.
        showAppSnack(context, 'New week planned: 21 meals inside your budget');
        Navigator.of(context).pop();
      case BudgetTooLow(:final lowestBudget):
        final useLowest = await showInfoDialog(
          context,
          title: 'No plan fits ${formatRs(int.parse(_budget.text))}',
          message: 'The lowest budget that works for $_familySize with your dishes is ${formatRs(lowestBudget)}. '
              'Raise the budget, or add cheaper dishes.',
          actionLabel: 'Use ${formatRs(lowestBudget)}',
        );
        if (!useLowest || !mounted) return;
        _budget.text = '$lowestBudget';
        await _create();
      case NotEnoughDishes(:final type, :final have, :final need):
        final meal = type.label.toLowerCase();
        final state = context.read<AppState>();
        final canLoad = await state.hasMissingSamples();
        if (!mounted) return;
        final solve = await showInfoDialog(
          context,
          title: 'Not enough $meal dishes',
          message: 'A full week needs at least $need $meal dishes you can eat, and you have $have. '
              '${canLoad ? 'Load the sample dishes, or add your own.' : 'Add more dishes, or remove a food to avoid.'}',
          actionLabel: canLoad ? 'Load sample dishes' : 'Open My dishes',
        );
        if (!solve || !mounted) return;
        if (canLoad) {
          if (await tryAction(context, state.addMissingSamples) && mounted) await _create();
        } else {
          state.tab.value = 1;
          Navigator.of(context).pop();
        }
      case null:
        break; // tryAction already showed a message
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const KpTopBar(title: 'Make a plan'),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 0, AppSpacing.screen, AppSpacing.lg),
          children: [
            Text.rich(
              TextSpan(
                text: 'Tell me about ',
                children: [
                  TextSpan(
                    text: 'your home',
                    style: AppText.h1.copyWith(color: AppColors.gray, fontWeight: FontWeight.w400),
                  ),
                ],
              ),
              style: AppText.h1,
            ),
            const SizedBox(height: AppSpacing.md),
            LabeledField(
              label: 'Weekly budget (Rs)',
              controller: _budget,
              hint: '7500',
              prefixIcon: LucideIcons.wallet,
              numeric: true,
              validator: Validators.budget,
            ),
            const SizedBox(height: AppSpacing.md),
            AppCard(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.sm, AppSpacing.sm),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Family size', style: AppText.label),
                        Text('People eating', style: AppText.caption),
                      ],
                    ),
                  ),
                  CircleIconButton(
                    icon: LucideIcons.minus,
                    tooltip: 'One less person',
                    background: AppColors.background,
                    onPressed: _familySize > 1 ? () => setState(() => _familySize--) : null,
                  ),
                  SizedBox(
                    width: 40,
                    child: Text('$_familySize', textAlign: TextAlign.center, style: AppText.h2),
                  ),
                  CircleIconButton(
                    icon: LucideIcons.plus,
                    tooltip: 'One more person',
                    filled: true,
                    onPressed: _familySize < 12 ? () => setState(() => _familySize++) : null,
                  ),
                ],
              ),
            ),
            const SectionLabel('Goal'),
            SegmentedPills(
              options: [for (final g in Goal.values) g.label],
              selected: _goal.index,
              onChanged: (i) => setState(() => _goal = Goal.values[i]),
            ),
            const SizedBox(height: AppSpacing.sm),
            AppCard(
              child: Row(
                children: [
                  const Icon(LucideIcons.flame, size: 20, color: AppColors.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text('${groupThousands(_goal.calories)} kcal a day', style: AppText.label),
                  ),
                  const AppChip(label: 'Auto', accent: true),
                ],
              ),
            ),
            const SectionLabel('Foods to avoid'),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                for (final food in _avoid) AppChip(label: food, onDelete: () => setState(() => _avoid.remove(food))),
                AppChip(label: 'Add', icon: LucideIcons.plus, accent: true, onTap: _addAvoid),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            AppCard(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.sm, AppSpacing.xs),
              child: Row(
                children: [
                  Expanded(child: Text('Same dish max 2 times a week', style: AppText.label)),
                  Switch(value: _maxTwice, onChanged: (v) => setState(() => _maxTwice = v)),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            PillButton(
              label: _busy ? 'Making your week' : 'Create my week',
              icon: LucideIcons.sparkles,
              busy: _busy,
              onPressed: _create,
            ),
            const SizedBox(height: AppSpacing.sm),
            PillButton(label: 'Save details only', variant: PillVariant.outline, onPressed: _busy ? null : _saveOnly),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Uses your ${context.watch<AppState>().dishes.length} saved dishes',
              textAlign: TextAlign.center,
              style: AppText.caption,
            ),
          ],
        ),
      ),
    );
  }
}
