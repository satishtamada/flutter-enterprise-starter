import 'package:core_design_system/core_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows an alert and dismisses it', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showAppAlertDialog(
                context: context,
                title: 'Notice',
                message: 'Saved successfully.',
                dismissLabel: 'Close',
                icon: Icons.info_outline,
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Notice'), findsOneWidget);
    expect(find.byIcon(Icons.info_outline), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Notice'), findsNothing);
  });

  testWidgets('returns the result selected in a confirmation dialog', (
    tester,
  ) async {
    bool? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                result = await showAppConfirmationDialog(
                  context: context,
                  title: 'Delete item?',
                  message: 'This action cannot be undone.',
                  cancelLabel: 'Cancel',
                  confirmLabel: 'Delete',
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(result, isTrue);
  });

  testWidgets('shows themed success and error snackbars', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Column(
              children: [
                TextButton(
                  onPressed: () => showAppSnackBar(
                    context: context,
                    message: 'Done',
                    tone: AppSnackBarTone.success,
                  ),
                  child: const Text('Success'),
                ),
                TextButton(
                  onPressed: () => showAppSnackBar(
                    context: context,
                    message: 'Failed',
                    tone: AppSnackBarTone.error,
                  ),
                  child: const Text('Error'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Success'));
    await tester.pump();
    expect(find.text('Done'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);

    await tester.tap(find.text('Error'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Failed'), findsOneWidget);
    expect(find.byIcon(Icons.error_outline), findsOneWidget);
  });
}
