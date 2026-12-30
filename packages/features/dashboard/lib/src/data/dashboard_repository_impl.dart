import 'package:core_network/core_network.dart';
import 'package:feature_dashboard/src/data/dummyjson_products_remote_data_source.dart';
import 'package:feature_dashboard/src/data/sources/dashboard_products_local_data_source.dart';
import 'package:feature_dashboard/src/domain/dashboard_product.dart';
import 'package:feature_dashboard/src/domain/dashboard_repository.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  const DashboardRepositoryImpl({
    required DashboardProductsRemoteDataSource remoteDataSource,
    required DashboardProductsLocalDataSource localDataSource,
  }) : _remoteDataSource = remoteDataSource,
       _localDataSource = localDataSource;

  final DashboardProductsRemoteDataSource _remoteDataSource;
  final DashboardProductsLocalDataSource _localDataSource;

  @override
  Future<DashboardProductCatalog> loadProducts() async {
    try {
      final products = (await _remoteDataSource.fetchProducts())
          .map((product) => product.toDomain())
          .toList(growable: false);
      await _localDataSource.replaceProducts(products);
      return DashboardProductCatalog(products: products, isStale: false);
    } on ApiException catch (error) {
      if (error.isCancellation) rethrow;

      final cachedProducts = await _localDataSource.readProducts();
      if (cachedProducts.isNotEmpty) {
        return DashboardProductCatalog(products: cachedProducts, isStale: true);
      }
      throw const DashboardProductsUnavailableException();
    }
  }
}
