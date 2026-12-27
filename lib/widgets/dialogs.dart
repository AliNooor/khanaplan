import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// "Are you sure?" dialog. Returns true when the user confirms.
/// Used for delete dish, reset sample dishes and delete all data.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Delete',
  bool danger = true,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
      title: Text(title, style: AppText.h2),
      content: Text(message, style: AppText.body.copyWith(color: AppColors.gray)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          style: TextButton.styleFrom(minimumSize: const Size(64, AppSizes.touch)),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: FilledButton.styleFrom(
            backgroundColor: danger ? AppColors.danger : AppColors.primary,
            minimumSize: const Size(64, AppSizes.touch),
            shape: const StadiumBorder(),
          ),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Small dialog with one text box. Returns the typed text, or null.
/// Used to add a food to avoid and to add an ingredient.
Future<String?> showTextInputDialog(
  BuildContext context, {
  required String title,
  required String hint,
  int maxLength = 40,
}) async {
  final controller = TextEditingController();
  final result = await showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
      title: Text(title, style: AppText.h2),
      content: TextField(
        controller: controller,
        autofocus: true,
        style: AppText.body,
        textCapitalization: TextCapitalization.sentences,
        maxLength: maxLength,
        decoration: InputDecoration(hintText: hint, counterText: ''),
        onSubmitted: (value) => Navigator.of(context).pop(value),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          style: TextButton.styleFrom(minimumSize: const Size(64, AppSizes.touch)),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(controller.text),
          style: FilledButton.styleFrom(
            minimumSize: const Size(64, AppSizes.touch),
            shape: const StadiumBorder(),
          ),
          child: const Text('Add'),
        ),
      ],
    ),
  );
  final text = result?.trim() ?? '';
  return text.isEmpty ? null : text;
}

/// Short message at the bottom of the screen.
void showAppSnack(BuildContext context, String message, {SnackBarAction? action}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message), action: action, persist: false));
}

/// Runs a database action. If it fails the user sees a message instead of a
/// crash. Returns true when it worked.
Future<bool> tryAction(
  BuildContext context,
  Future<void> Function() action, {
  String error = 'Could not save. Please try again.',
}) async {
  try {
    await action();
    return true;
  } catch (e) {
    debugPrint('Action failed: $e');
    if (context.mounted) showAppSnack(context, error);
    return false;
  }
}

/// Explains a problem. With [actionLabel] there is also a button that solves
/// it, and the result is true when the user taps that button.
Future<bool> showInfoDialog(
  BuildContext context, {
  required String title,
  required String message,
  String? actionLabel,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
        title: Text(title, style: AppText.h2),
        content: Text(message, style: AppText.body.copyWith(color: AppColors.gray)),
        actions: [
          if (actionLabel != null)
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              style: TextButton.styleFrom(minimumSize: const Size(64, AppSizes.touch)),
              child: const Text('OK'),
            ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(actionLabel != null),
            style: FilledButton.styleFrom(
              minimumSize: const Size(64, AppSizes.touch),
              shape: const StadiumBorder(),
            ),
            child: Text(actionLabel ?? 'OK'),
          ),
        ],
      ),
    ) ??
    false;
