class DashboardProduct {
  const DashboardProduct({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.thumbnail,
  });

  final int id;
  final String title;
  final String description;
  final double price;
  final String thumbnail;
}

class DashboardProductCatalog {
  DashboardProductCatalog({
    required Iterable<DashboardProduct> products,
    required this.isStale,
  }) : products = List.unmodifiable(products);

  final List<DashboardProduct> products;
  final bool isStale;
}

class DashboardProductsUnavailableException implements Exception {
  const DashboardProductsUnavailableException();
}
