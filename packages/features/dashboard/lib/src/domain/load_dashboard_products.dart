import 'package:feature_dashboard/src/domain/dashboard_product.dart';
import 'package:feature_dashboard/src/domain/dashboard_repository.dart';

class LoadDashboardProducts {
  const LoadDashboardProducts(this._repository);

  final DashboardRepository _repository;

  Future<DashboardProductCatalog> call() => _repository.loadProducts();
}
