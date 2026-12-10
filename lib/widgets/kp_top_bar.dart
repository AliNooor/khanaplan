import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_theme.dart';
import 'circle_icon_button.dart';

/// Top bar for pushed screens: the same round back (or close) button in the
/// top left, a centered title and optional actions.
/// Used on Make a plan, Dish detail and Add / edit dish.
class KpTopBar extends StatelessWidget implements PreferredSizeWidget {
  const KpTopBar({
    super.key,
    this.title = '',
    this.actions = const [],
    this.close = false,
  });

  final String title;
  final List<Widget> actions;

  /// Shows an X instead of a back arrow (used by the form).
  final bool close;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: 64,
      centerTitle: true,
      automaticallyImplyLeading: false,
      leadingWidth: 64,
      leading: Padding(
        padding: const EdgeInsets.only(left: AppSpacing.sm),
        child: Center(
          child: CircleIconButton(
            icon: close ? LucideIcons.x : LucideIcons.chevronLeft,
            tooltip: close ? 'Close' : 'Back',
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ),
      ),
      title: Text(title),
      actions: [
        for (final action in actions)
          Padding(padding: const EdgeInsets.only(left: AppSpacing.sm), child: action),
        const SizedBox(width: AppSpacing.sm + 2),
      ],
    );
  }
}
