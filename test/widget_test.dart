import 'package:feature_authentication/feature_authentication.dart';
import 'package:feature_dashboard/feature_dashboard.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_enterprise_starter/src/app.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('dashboard shell keeps independent feature routes', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authSessionProvider.overrideWith(_TestAuthSessionController.new),
          dashboardRepositoryProvider.overrideWithValue(
            _TestDashboardRepository(),
          ),
          themeModeProvider.overrideWith(_TestThemeModeController.new),
          appLocaleProvider.overrideWith(_TestAppLocaleController.new),
          appPermissionRepositoryProvider.overrideWithValue(
            _TestAppPermissionRepository(),
          ),
        ],
        child: const EnterpriseApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sample product'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Sign in to view your profile.'), findsOneWidget);

    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'emilys');
    await tester.enterText(find.byType(TextFormField).at(1), 'emilyspass');
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(find.text('Emily Johnson'), findsOneWidget);
    expect(find.text('emily.johnson@x.dummyjson.com'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('App permissions'), findsOneWidget);

    await tester.tap(find.byType(DropdownButton<Locale>).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('हिन्दी').last);
    await tester.pumpAndSettle();
    expect(find.text('दिखावट'), findsOneWidget);

    await tester.tap(find.text('डैशबोर्ड'));
    await tester.pumpAndSettle();
    expect(find.text('उत्पाद'), findsOneWidget);
    expect(find.text('Sample product'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('ऐप से बाहर निकलें?'), findsOneWidget);
    expect(
      find.text('क्या आप वाकई ऐप से बाहर निकलना चाहते हैं?'),
      findsOneWidget,
    );

    await tester.tap(find.text('रद्द करें'));
    await tester.pumpAndSettle();
    expect(find.text('ऐप से बाहर निकलें?'), findsNothing);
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

class _TestAppPermissionRepository implements AppPermissionRepository {
  @override
  Future<Map<AppPermission, AppPermissionStatus>> checkPermissions() async => {
    for (final permission in AppPermission.values)
      permission: AppPermissionStatus.denied,
  };

  @override
  Future<Map<AppPermission, AppPermissionStatus>> requestPermission(
    AppPermission permission,
  ) => checkPermissions();

  @override
  Future<bool> openAppSettings() async => true;
}

class _TestDashboardRepository implements DashboardRepository {
  @override
  Future<DashboardProductCatalog> loadProducts() async =>
      DashboardProductCatalog(
        products: [
          const DashboardProduct(
            id: 1,
            title: 'Sample product',
            description: 'A test product.',
            price: 10,
            thumbnail: '',
          ),
        ],
        isStale: false,
      );
}

class _TestAuthSessionController extends AuthSessionController {
  @override
  Future<AuthenticatedUser?> build() async => null;

  @override
  Future<bool> login({
    required String username,
    required String password,
  }) async {
    state = const AsyncData(
      AuthenticatedUser(
        id: 1,
        username: 'emilys',
        email: 'emily.johnson@x.dummyjson.com',
        firstName: 'Emily',
        lastName: 'Johnson',
        gender: 'female',
        imageUrl: 'https://dummyjson.com/icon/emilys/128',
      ),
    );
    return true;
  }
}
