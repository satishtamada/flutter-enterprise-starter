import 'package:flutter/material.dart';

enum AppSnackBarTone { neutral, success, error }

Future<void> showAppAlertDialog({
  required BuildContext context,
  required String title,
  required String message,
  required String dismissLabel,
  IconData? icon,
}) {
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      icon: icon == null ? null : Icon(icon),
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(dismissLabel),
        ),
      ],
    ),
  );
}

Future<bool> showAppConfirmationDialog({
  required BuildContext context,
  required String title,
  required String message,
  required String cancelLabel,
  required String confirmLabel,
  IconData? icon,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      icon: icon == null ? null : Icon(icon),
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(cancelLabel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

void showAppSnackBar({
  required BuildContext context,
  required String message,
  AppSnackBarTone tone = AppSnackBarTone.neutral,
}) {
  final colorScheme = Theme.of(context).colorScheme;
  final (backgroundColor, foregroundColor, icon) = switch (tone) {
    AppSnackBarTone.neutral => (
      colorScheme.inverseSurface,
      colorScheme.onInverseSurface,
      null,
    ),
    AppSnackBarTone.success => (
      colorScheme.primaryContainer,
      colorScheme.onPrimaryContainer,
      Icons.check_circle_outline,
    ),
    AppSnackBarTone.error => (
      colorScheme.errorContainer,
      colorScheme.onErrorContainer,
      Icons.error_outline,
    ),
  };

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        backgroundColor: backgroundColor,
        content: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, color: foregroundColor),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Text(message, style: TextStyle(color: foregroundColor)),
            ),
          ],
        ),
      ),
    );
}
