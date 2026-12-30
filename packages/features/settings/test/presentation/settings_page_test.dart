import 'package:feature_settings/feature_settings.dart';
import 'package:core_localization/core_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('changes the selected theme and requests permissions', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final permissions = _FakePermissionsRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          themeModeProvider.overrideWith(_TestThemeModeController.new),
          appLocaleProvider.overrideWith(_TestAppLocaleController.new),
          appPermissionRepositoryProvider.overrideWithValue(permissions),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const SettingsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('System'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('App permissions'), findsOneWidget);
    expect(find.text('Camera'), findsOneWidget);

    await tester.tap(find.byType(DropdownButton<ThemeMode>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark').last);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<DropdownButton<ThemeMode>>(
            find.byType(DropdownButton<ThemeMode>),
          )
          .value,
      ThemeMode.dark,
    );

    await tester.tap(find.byType(DropdownButton<Locale>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('हिन्दी').last);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<DropdownButton<Locale>>(find.byType(DropdownButton<Locale>))
          .value
          ?.languageCode,
      'hi',
    );

    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('permission-camera')),
        matching: find.text('Allow'),
      ),
    );
    await tester.pumpAndSettle();

    expect(permissions.requestedPermission, AppPermission.camera);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('permission-camera')),
        matching: find.textContaining('Allowed'),
      ),
      findsOneWidget,
    );
  });
}

class _TestThemeModeController extends ThemeModeController {
  @override
  Future<ThemeMode> build() async => ThemeMode.system;
}

class _TestAppLocaleController extends AppLocaleController {
  @override
  Future<Locale> build() async => const Locale('en');
}

class _FakePermissionsRepository implements AppPermissionRepository {
  AppPermission? requestedPermission;

  Map<AppPermission, AppPermissionStatus> _statuses = {
    for (final permission in AppPermission.values)
      permission: AppPermissionStatus.denied,
  };

  @override
  Future<Map<AppPermission, AppPermissionStatus>> checkPermissions() async =>
      _statuses;

  @override
  Future<Map<AppPermission, AppPermissionStatus>> requestPermission(
    AppPermission permission,
  ) async {
    requestedPermission = permission;
    _statuses = {..._statuses, permission: AppPermissionStatus.granted};
    return _statuses;
  }

  @override
  Future<bool> openAppSettings() async => true;
}
