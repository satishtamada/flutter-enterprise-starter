import 'package:feature_dashboard/feature_dashboard.dart';
import 'package:core_localization/core_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders products and stale-cache status', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dashboardRepositoryProvider.overrideWithValue(
            _FakeDashboardRepository(
              DashboardProductCatalog(products: [_product], isStale: true),
            ),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const DashboardPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Desk lamp'), findsOneWidget);
    expect(find.text('A warm reading light'), findsOneWidget);
    expect(find.text('Price: \$24.50'), findsOneWidget);
    expect(
      find.text('Showing saved products. This list may be out of date.'),
      findsOneWidget,
    );
  });

  testWidgets('offers retry when no products could be loaded', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dashboardRepositoryProvider.overrideWithValue(
            _FailingDashboardRepository(),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const DashboardPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Could not load products. Check your connection and try again.',
      ),
      findsOneWidget,
    );
    expect(find.text('Retry'), findsOneWidget);
  });
}

const _product = DashboardProduct(
  id: 1,
  title: 'Desk lamp',
  description: 'A warm reading light',
  price: 24.5,
  thumbnail: '',
);

class _FakeDashboardRepository implements DashboardRepository {
  const _FakeDashboardRepository(this.catalog);

  final DashboardProductCatalog catalog;

  @override
  Future<DashboardProductCatalog> loadProducts() async => catalog;
}

class _FailingDashboardRepository implements DashboardRepository {
  @override
  Future<DashboardProductCatalog> loadProducts() =>
      Future.error(const DashboardProductsUnavailableException());
}
