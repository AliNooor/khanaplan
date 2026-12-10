import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../models/dish.dart';
import '../theme/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/app_chip.dart';
import '../widgets/dialogs.dart';
import '../widgets/kp_top_bar.dart';
import '../widgets/labeled_field.dart';
import '../widgets/pill_button.dart';
import '../widgets/section_label.dart';
import '../widgets/segmented_pills.dart';

/// Pushed form screen, shared by Add dish and Edit dish.
/// Checks the input before "saving" (nothing is stored until Assignment 3).
class DishFormScreen extends StatefulWidget {
  const DishFormScreen({super.key, this.dish});

  /// null = Add dish, otherwise Edit dish with the fields filled in.
  final Dish? dish;

  @override
  State<DishFormScreen> createState() => _DishFormScreenState();
}

class _DishFormScreenState extends State<DishFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.dish?.fullName ?? '');
  late final _price = TextEditingController(text: widget.dish == null ? '' : '${widget.dish!.price}');
  late final _calories = TextEditingController(text: widget.dish == null ? '' : '${widget.dish!.calories}');
  late final _protein = TextEditingController(text: widget.dish == null ? '' : '${widget.dish!.protein}');
  late int _mealType = (widget.dish?.mealType ?? MealType.lunch).index;
  late bool _vegetarian = widget.dish?.vegetarian ?? true;
  late final List<String> _ingredients = [
    for (final i in widget.dish?.ingredients ?? const <Ingredient>[]) '${i.name} ${i.amount}',
  ];
  bool _submitted = false;

  bool get _isEdit => widget.dish != null;

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _calories.dispose();
    _protein.dispose();
    super.dispose();
  }

  String? _required(String? value) =>
      (value == null || value.trim().isEmpty) ? 'Dish name cannot be empty' : null;

  FormFieldValidator<String> _moreThanZero(String field) => (value) {
        final number = int.tryParse(value ?? '');
        if (number == null) return 'Enter a number';
        if (number <= 0) return '$field must be more than 0';
        return null;
      };

  String? _protein0(String? value) {
    final number = int.tryParse(value ?? '');
    if (number == null) return 'Enter a number';
    return null;
  }

  Future<void> _addIngredient() async {
    final item = await showTextInputDialog(context, title: 'Add ingredient', hint: 'For example: Onion 1');
    if (item != null) setState(() => _ingredients.add(item));
  }

  void _save() {
    setState(() => _submitted = true);
    final valid = _formKey.currentState!.validate();
    if (!valid || _ingredients.isEmpty) {
      showAppSnack(context, 'Please fix the fields in red');
      return;
    }
    showAppSnack(context, '${_name.text.trim()} saved (demo: data is saved in Assignment 3)');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final noIngredients = _submitted && _ingredients.isEmpty;

    return Scaffold(
      appBar: KpTopBar(title: _isEdit ? 'Edit dish' : 'Add dish', close: true),
      body: Form(
        key: _formKey,
        autovalidateMode: _submitted ? AutovalidateMode.onUserInteraction : AutovalidateMode.disabled,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 0, AppSpacing.screen, AppSpacing.lg),
          children: [
            LabeledField(
              label: 'Dish name',
              controller: _name,
              hint: 'Chana daal + roti',
              validator: _required,
            ),
            const SectionLabel('Meal type'),
            SegmentedPills(
              options: [for (final t in MealType.values) t.label],
              selected: _mealType,
              onChanged: (i) => setState(() => _mealType = i),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: LabeledField(
                    label: 'Price (Rs)',
                    controller: _price,
                    hint: '60',
                    numeric: true,
                    validator: _moreThanZero('Price'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: LabeledField(
                    label: 'Calories',
                    controller: _calories,
                    hint: '520',
                    numeric: true,
                    validator: _moreThanZero('Calories'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: LabeledField(
                    label: 'Protein (g)',
                    controller: _protein,
                    hint: '19',
                    numeric: true,
                    validator: _protein0,
                  ),
                ),
              ],
            ),
            const SectionLabel('Ingredients'),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                for (final item in _ingredients)
                  AppChip(label: item, onDelete: () => setState(() => _ingredients.remove(item))),
                AppChip(label: 'Add', icon: LucideIcons.plus, accent: true, onTap: _addIngredient),
              ],
            ),
            if (noIngredients)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs, left: 4),
                child: Row(
                  children: [
                    const Icon(LucideIcons.alertCircle, size: 14, color: AppColors.danger),
                    const SizedBox(width: 6),
                    Text('Add at least 1 ingredient', style: AppText.caption.copyWith(color: AppColors.danger)),
                  ],
                ),
              ),
            const SizedBox(height: AppSpacing.md),
            AppCard(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.sm, AppSpacing.xs),
              child: Row(
                children: [
                  const Icon(LucideIcons.leaf, size: 20, color: AppColors.primary),
                  const SizedBox(width: 10),
                  Expanded(child: Text('Vegetarian', style: AppText.label)),
                  Switch(value: _vegetarian, onChanged: (v) => setState(() => _vegetarian = v)),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            PillButton(label: 'Save dish', icon: LucideIcons.check, onPressed: _save),
          ],
        ),
      ),
    );
  }
}
