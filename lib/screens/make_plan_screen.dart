import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data/mock_data.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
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
/// builds the week. Returns true to the Week screen when a plan is created.
class MakePlanScreen extends StatefulWidget {
  const MakePlanScreen({super.key});

  @override
  State<MakePlanScreen> createState() => _MakePlanScreenState();
}

class _MakePlanScreenState extends State<MakePlanScreen> {
  static const _goals = ['Lose', 'Keep', 'Gain'];
  static const _goalKcal = [1700, 2000, 2400];

  final _formKey = GlobalKey<FormState>();
  final _budget = TextEditingController(text: '${MockData.weeklyBudget}');
  int _familySize = MockData.familySize;
  int _goal = 1;
  bool _maxTwice = true;
  final List<String> _avoid = [...MockData.avoidFoods];

  @override
  void dispose() {
    _budget.dispose();
    super.dispose();
  }

  String? _validateBudget(String? value) {
    final amount = int.tryParse(value ?? '');
    if (amount == null) return 'Enter your weekly budget in rupees';
    if (amount < 1000) return 'Budget must be at least Rs 1,000';
    return null;
  }

  Future<void> _addAvoid() async {
    final food = await showTextInputDialog(context, title: 'Food to avoid', hint: 'For example: Mutton');
    if (food != null && !_avoid.contains(food)) setState(() => _avoid.add(food));
  }

  void _create() {
    if (!_formKey.currentState!.validate()) return;
    // Shown before closing so the message stays on the Week screen.
    showAppSnack(context, 'New week planned: 21 meals inside your budget');
    Navigator.of(context).pop(true);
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
              validator: _validateBudget,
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
              options: _goals,
              selected: _goal,
              onChanged: (i) => setState(() => _goal = i),
            ),
            const SizedBox(height: AppSpacing.sm),
            AppCard(
              child: Row(
                children: [
                  const Icon(LucideIcons.flame, size: 20, color: AppColors.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text('${groupThousands(_goalKcal[_goal])} kcal a day', style: AppText.label),
                  ),
                  const AppChip(label: 'Auto', accent: true),
                ],
              ),
            ),
            const SectionLabel('Foods to avoid'),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                for (final food in _avoid)
                  AppChip(label: food, onDelete: () => setState(() => _avoid.remove(food))),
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
            PillButton(label: 'Create my week', icon: LucideIcons.sparkles, onPressed: _create),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Uses your ${MockData.dishes.length} saved dishes',
              textAlign: TextAlign.center,
              style: AppText.caption,
            ),
          ],
        ),
      ),
    );
  }
}
