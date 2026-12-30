import 'dart:async';

import 'package:core_design_system/core_design_system.dart';
import 'package:core_localization/core_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ExitConfirmationScope extends StatefulWidget {
  const ExitConfirmationScope({required this.child, super.key});

  final Widget child;

  @override
  State<ExitConfirmationScope> createState() => _ExitConfirmationScopeState();
}

class _ExitConfirmationScopeState extends State<ExitConfirmationScope> {
  bool _isShowingExitDialog = false;

  Future<void> _confirmExit() async {
    if (_isShowingExitDialog) return;

    _isShowingExitDialog = true;
    try {
      final localizations = AppLocalizations.of(context);
      final shouldExit = await showAppConfirmationDialog(
        context: context,
        title: localizations.exitAppTitle,
        message: localizations.exitAppMessage,
        cancelLabel: localizations.exitAppCancel,
        confirmLabel: localizations.exitAppConfirm,
        icon: Icons.exit_to_app,
      );
      if (shouldExit && mounted) {
        await SystemNavigator.pop();
      }
    } finally {
      _isShowingExitDialog = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_confirmExit());
      },
      child: widget.child,
    );
  }
}
