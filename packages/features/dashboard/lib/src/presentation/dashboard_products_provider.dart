import 'package:core_database/core_database.dart';
import 'package:core_network/core_network.dart';
import 'package:feature_dashboard/src/data/dashboard_repository_impl.dart';
import 'package:feature_dashboard/src/data/dummyjson_products_remote_data_source.dart';
import 'package:feature_dashboard/src/data/sources/dashboard_products_local_data_source.dart';
import 'package:feature_dashboard/src/domain/dashboard_product.dart';
import 'package:feature_dashboard/src/domain/dashboard_repository.dart';
import 'package:feature_dashboard/src/domain/load_dashboard_products.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  final database = ref.watch(appDatabaseProvider);
  return DashboardRepositoryImpl(
    remoteDataSource: DummyJsonProductsRemoteDataSource(
      ApiClient(baseUrl: 'https://dummyjson.com'),
    ),
    localDataSource: DashboardProductsLocalDataSource(database),
  );
});

final dashboardProductsProvider =
    AsyncNotifierProvider<DashboardProductsController, DashboardProductCatalog>(
      DashboardProductsController.new,
    );

class DashboardProductsController
    extends AsyncNotifier<DashboardProductCatalog> {
  LoadDashboardProducts get _loadProducts =>
      LoadDashboardProducts(ref.read(dashboardRepositoryProvider));

  @override
  Future<DashboardProductCatalog> build() => _loadProducts();

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_loadProducts.call);
  }
}
