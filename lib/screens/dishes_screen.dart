import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../app_router.dart';
import '../data/dish_repository.dart';
import '../models/dish.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/app_chip.dart';
import '../widgets/dialogs.dart';
import '../widgets/dish_tile.dart';
import '../widgets/empty_state.dart';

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
  List<Dish>? _visible; // null until the first search is done
  int _request = 0;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// Runs on start and every time the saved dishes change.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    context.watch<AppState>();
    _refresh();
  }

  /// Asks SQLite for the matching dishes. Typing fast starts several searches,
  /// so only the answer to the newest one is shown.
  Future<void> _refresh() async {
    final request = ++_request;
    List<Dish>? found;
    await tryAction(
      context,
      () async => found = await context.read<AppState>().findDishes(query: _search.text, type: _filter, sort: _sort),
      error: 'Could not read your dishes. Please try again.',
    );
    if (!mounted || request != _request) return;
    setState(() => _visible = found ?? _visible ?? const []);
  }

  void _setFilter(MealType? type) {
    setState(() => _filter = type);
    _refresh();
  }

  void _clearSearch() {
    _search.clear();
    _setFilter(null);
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
                trailing: option == _sort ? const Icon(LucideIcons.check, color: AppColors.primary) : null,
                onTap: () => Navigator.of(context).pop(option),
              ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() => _sort = picked);
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final all = state.dishes;
    final dishes = _visible;
    int count(MealType? type) => type == null ? all.length : all.where((d) => d.mealType == type).length;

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
                  Text('${all.length} saved', style: AppText.caption),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
              child: TextField(
                controller: _search,
                onChanged: (_) {
                  setState(() {}); // shows or hides the clear button
                  _refresh();
                },
                style: AppText.body,
                textInputAction: TextInputAction.search,
                // Otherwise the keyboard opens again when the user comes back from a dish.
                onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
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
                            _refresh();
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
                    count: count(null),
                    selected: _filter == null,
                    onTap: () => _setFilter(null),
                  ),
                  for (final type in MealType.values) ...[
                    const SizedBox(width: AppSpacing.sm),
                    AppChip(
                      label: type.label,
                      count: count(type),
                      selected: _filter == type,
                      onTap: () => _setFilter(type),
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
              child: dishes == null
                  ? const Center(child: CircularProgressIndicator())
                  : all.isEmpty
                      ? EmptyState(
                          icon: LucideIcons.utensils,
                          title: 'No dishes saved',
                          message: 'Add your own dish with the + button, or start with the sample dishes.',
                          actionLabel: 'Load sample dishes',
                          onAction: () => tryAction(context, state.loadSampleDishes),
                        )
                      : dishes.isEmpty
                          ? EmptyState(
                              icon: LucideIcons.searchX,
                              title: 'No dishes found',
                              message: _search.text.trim().isEmpty
                                  ? 'You have no ${_filter?.label.toLowerCase()} dishes yet.'
                                  : 'No saved dish matches "${_search.text.trim()}". Try another name or meal type.',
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
                                  subtitle: '${dish.calories} kcal · ${dish.protein} g protein',
                                  price: formatRs(dish.price),
                                  onTap: () =>
                                      Navigator.of(context).pushNamed(AppRoutes.dishDetail, arguments: dish.id),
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
