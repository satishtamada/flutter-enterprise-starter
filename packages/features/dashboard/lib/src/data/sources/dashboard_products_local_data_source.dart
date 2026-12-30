import 'package:core_database/core_database.dart';
import 'package:feature_dashboard/src/domain/dashboard_product.dart';

class DashboardProductsLocalDataSource {
  const DashboardProductsLocalDataSource(this._database);

  final AppDatabase _database;

  Future<List<DashboardProduct>> readProducts() async {
    final cachedProducts = await _database.readCachedProducts();
    return cachedProducts
        .map(
          (product) => DashboardProduct(
            id: product.id,
            title: product.title,
            description: product.description,
            price: product.price,
            thumbnail: product.thumbnail,
          ),
        )
        .toList(growable: false);
  }

  Future<void> replaceProducts(Iterable<DashboardProduct> products) {
    return _database.replaceCachedProducts(
      products.map(
        (product) => ProductCacheItem(
          id: product.id,
          title: product.title,
          description: product.description,
          price: product.price,
          thumbnail: product.thumbnail,
        ),
      ),
    );
  }
}
