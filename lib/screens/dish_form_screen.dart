import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../models/dish.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';
import '../widgets/app_card.dart';
import '../widgets/app_chip.dart';
import '../widgets/dialogs.dart';
import '../widgets/kp_top_bar.dart';
import '../widgets/labeled_field.dart';
import '../widgets/pill_button.dart';
import '../widgets/section_label.dart';
import '../widgets/segmented_pills.dart';

/// Pushed form screen, shared by Add dish and Edit dish.
/// Checks the input, then saves the dish in SQLite.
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
  late final List<Ingredient> _ingredients = [...?widget.dish?.ingredients];
  bool _submitted = false;
  bool _saving = false;

  bool get _isEdit => widget.dish != null;

  /// Everything the user can change, as one text. Different from the first
  /// one means there are unsaved changes.
  String get _content => [
        _name.text, _price.text, _calories.text, _protein.text, _mealType, _vegetarian, //
        for (final i in _ingredients) i.text,
      ].join('\n');
  late final String _firstContent;

  @override
  void initState() {
    super.initState();
    _firstContent = _content;
  }

  /// Back or X: asks first when something would be lost.
  Future<void> _leave() async {
    final navigator = Navigator.of(context);
    if (_content != _firstContent) {
      final leave = await showConfirmDialog(
        context,
        title: 'Leave without saving?',
        message: _isEdit ? 'Your changes to this dish will be lost.' : 'This new dish will be lost.',
        confirmLabel: 'Leave',
      );
      if (!leave || !mounted) return;
    }
    navigator.pop();
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _calories.dispose();
    _protein.dispose();
    super.dispose();
  }

  Future<void> _addIngredient() async {
    final item = await showTextInputDialog(context, title: 'Add ingredient', hint: 'For example: Onion 1');
    if (item == null || !mounted) return;
    final added = Ingredient.parse(item);
    if (!RegExp(r'\p{L}', unicode: true).hasMatch(added.name)) {
      showAppSnack(context, 'Write the name first, for example: Onion 1');
      return;
    }
    if (_ingredients.any((i) => i.name.toLowerCase() == added.name.toLowerCase())) {
      showAppSnack(context, '${added.name} is already in the list');
      return;
    }
    setState(() => _ingredients.add(added));
  }

  /// "Chana daal + roti" is saved as name "Chana daal" and side "roti".
  Dish _readForm() {
    final text = _name.text.trim().replaceAll(RegExp(r'\s+'), ' ');
    final plus = text.indexOf(' + ');
    return Dish(
      id: widget.dish?.id,
      name: plus < 0 ? text : text.substring(0, plus),
      side: plus < 0 ? null : text.substring(plus + 3),
      mealType: MealType.values[_mealType],
      price: int.parse(_price.text),
      calories: int.parse(_calories.text),
      protein: int.parse(_protein.text),
      vegetarian: _vegetarian,
      ingredients: _ingredients,
    );
  }

  Future<void> _save() async {
    setState(() => _submitted = true);
    final valid = _formKey.currentState!.validate();
    if (!valid || _ingredients.isEmpty) {
      showAppSnack(context, 'Please fix the fields in red');
      return;
    }
    final state = context.read<AppState>();
    final dish = _readForm();
    if (state.isDuplicate(dish)) {
      showAppSnack(context, 'You already have ${dish.fullName} for ${dish.mealType.label.toLowerCase()}');
      return;
    }
    setState(() => _saving = true);
    final saved = await tryAction(context, () => state.saveDish(dish));
    if (!mounted) return;
    setState(() => _saving = false);
    if (!saved) return;
    showAppSnack(context, '${dish.name} saved');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final noIngredients = _submitted && _ingredients.isEmpty;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: Scaffold(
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
                validator: Validators.dishName,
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
                      validator: Validators.price,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: LabeledField(
                      label: 'Calories',
                      controller: _calories,
                      hint: '520',
                      numeric: true,
                      validator: Validators.calories,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: LabeledField(
                      label: 'Protein (g)',
                      controller: _protein,
                      hint: '19',
                      numeric: true,
                      validator: Validators.protein,
                    ),
                  ),
                ],
              ),
              const SectionLabel('Ingredients'),
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  for (final item in _ingredients)
                    AppChip(label: item.text, onDelete: () => setState(() => _ingredients.remove(item))),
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
              PillButton(
                  label: _saving ? 'Saving' : 'Save dish', icon: LucideIcons.check, busy: _saving, onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }
}
