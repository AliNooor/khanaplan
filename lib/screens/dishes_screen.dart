import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../app_router.dart';
import '../data/mock_data.dart';
import '../models/dish.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/app_chip.dart';
import '../widgets/dish_tile.dart';
import '../widgets/empty_state.dart';

enum DishSort { priceLow, priceHigh, proteinHigh, proteinLow }

extension on DishSort {
  String get label => switch (this) {
        DishSort.priceLow => 'Price: low to high',
        DishSort.priceHigh => 'Price: high to low',
        DishSort.proteinHigh => 'Protein: high to low',
        DishSort.proteinLow => 'Protein: low to high',
      };
}

/// Tab 2: the main dish list. Search, filter by meal type and sort.
class DishesScreen extends StatefulWidget {
  const DishesScreen({super.key});

  @override
  State<DishesScreen> createState() => _DishesScreenState();
}

class _DishesScreenState extends State<DishesScreen> {
  final _search = TextEditingController();
  MealType? _filter; // null = All
  DishSort _sort = DishSort.priceLow;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Dish> get _visible {
    final query = _search.text.trim().toLowerCase();
    final list = MockData.dishes
        .where((d) => _filter == null || d.mealType == _filter)
        .where((d) => query.isEmpty || d.fullName.toLowerCase().contains(query))
        .toList();
    list.sort((a, b) => switch (_sort) {
          DishSort.priceLow => a.price.compareTo(b.price),
          DishSort.priceHigh => b.price.compareTo(a.price),
          DishSort.proteinHigh => b.protein.compareTo(a.protein),
          DishSort.proteinLow => a.protein.compareTo(b.protein),
        });
    return list;
  }

  int _count(MealType? type) =>
      type == null ? MockData.dishes.length : MockData.dishes.where((d) => d.mealType == type).length;

  void _clearSearch() {
    _search.clear();
    setState(() => _filter = null);
  }

  Future<void> _pickSort() async {
    final picked = await showModalBottomSheet<DishSort>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 0, AppSpacing.screen, AppSpacing.sm),
              child: Text('Sort dishes', style: AppText.h2),
            ),
            for (final option in DishSort.values)
              ListTile(
                minTileHeight: 56,
                contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
                title: Text(option.label, style: AppText.body),
                trailing: option == _sort
                    ? const Icon(LucideIcons.check, color: AppColors.primary)
                    : null,
                onTap: () => Navigator.of(context).pop(option),
              ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );
    if (picked != null) setState(() => _sort = picked);
  }

  @override
  Widget build(BuildContext context) {
    final dishes = _visible;

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add dish',
        onPressed: () => Navigator.of(context).pushNamed(AppRoutes.dishForm),
        child: const Icon(LucideIcons.plus),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 12, AppSpacing.screen, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(child: Text('My dishes', style: AppText.h1)),
                  Text('${MockData.dishes.length} saved', style: AppText.caption),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
              child: TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                style: AppText.body,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Search dishes',
                  prefixIcon: const Icon(LucideIcons.search, size: 20),
                  suffixIcon: _search.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          icon: const Icon(LucideIcons.x, size: 18),
                          onPressed: () {
                            _search.clear();
                            setState(() {});
                          },
                        ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
              child: Row(
                children: [
                  AppChip(
                    label: 'All',
                    count: _count(null),
                    selected: _filter == null,
                    onTap: () => setState(() => _filter = null),
                  ),
                  for (final type in MealType.values) ...[
                    const SizedBox(width: AppSpacing.sm),
                    AppChip(
                      label: type.label,
                      count: _count(type),
                      selected: _filter == type,
                      onTap: () => setState(() => _filter = type),
                    ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen - 8),
              child: TextButton.icon(
                onPressed: _pickSort,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.ink,
                  minimumSize: const Size(AppSizes.touch, AppSizes.touch),
                  textStyle: AppText.label.copyWith(fontSize: 14),
                ),
                icon: const Icon(LucideIcons.arrowUpDown, size: 16),
                label: Text(_sort.label),
              ),
            ),
            Expanded(
              child: dishes.isEmpty
                  ? EmptyState(
                      icon: LucideIcons.searchX,
                      title: 'No dishes found',
                      message: 'No saved dish matches "${_search.text.trim()}". Try another name or meal type.',
                      actionLabel: 'Clear search',
                      onAction: _clearSearch,
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 0, AppSpacing.screen, 96),
                      itemCount: dishes.length,
                      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.cardGap),
                      itemBuilder: (context, i) {
                        final dish = dishes[i];
                        return DishTile(
                          dish: dish,
                          subtitle: '${dish.mealType.label} · ${dish.calories} kcal · ${dish.protein} g protein',
                          price: formatRs(dish.price),
                          onTap: () => Navigator.of(context).pushNamed(AppRoutes.dishDetail, arguments: dish),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
