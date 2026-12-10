import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Small gray heading above a group of fields or cards.
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md, bottom: AppSpacing.sm),
      child: Text(text, style: AppText.caption.copyWith(fontWeight: FontWeight.w500)),
    );
  }
}
