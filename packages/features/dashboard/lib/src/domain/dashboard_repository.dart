import 'package:feature_dashboard/src/domain/dashboard_product.dart';

abstract interface class DashboardRepository {
  Future<DashboardProductCatalog> loadProducts();
}
