import 'package:core_network/core_network.dart';
import 'package:feature_dashboard/src/data/models/dashboard_product_dto.dart';

abstract interface class DashboardProductsRemoteDataSource {
  Future<List<DashboardProductDto>> fetchProducts();
}

class DummyJsonProductsRemoteDataSource
    implements DashboardProductsRemoteDataSource {
  const DummyJsonProductsRemoteDataSource(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<List<DashboardProductDto>> fetchProducts() async {
    final response = await _apiClient.getJson('/products');
    final products = response['products'];
    if (products is! List) {
      throw const FormatException('Invalid products response.');
    }

    return products
        .map((product) {
          if (product is! Map) {
            throw const FormatException('Invalid product response.');
          }
          return DashboardProductDto.fromJson(
            Map<String, Object?>.from(product),
          );
        })
        .toList(growable: false);
  }
}
