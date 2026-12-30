import 'package:core_localization/core_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:feature_dashboard/src/domain/dashboard_product.dart';
import 'package:feature_dashboard/src/presentation/dashboard_products_provider.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final products = ref.watch(dashboardProductsProvider);
    final controller = ref.read(dashboardProductsProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.productsTitle),
        actions: [
          IconButton(
            onPressed: controller.refresh,
            tooltip: strings.refreshProducts,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: products.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) =>
            _LoadError(onRetry: controller.refresh, strings: strings),
        data: (catalog) => _ProductCatalog(
          catalog: catalog,
          onRefresh: controller.refresh,
          strings: strings,
        ),
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.onRetry, required this.strings});

  final VoidCallback onRetry;
  final AppLocalizations strings;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off, size: 40),
            const SizedBox(height: 12),
            Text(strings.productsLoadError, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(onPressed: onRetry, child: Text(strings.retry)),
          ],
        ),
      ),
    );
  }
}

class _ProductCatalog extends StatelessWidget {
  const _ProductCatalog({
    required this.catalog,
    required this.onRefresh,
    required this.strings,
  });

  final DashboardProductCatalog catalog;
  final Future<void> Function() onRefresh;
  final AppLocalizations strings;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (catalog.isStale)
          Material(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  Icon(Icons.cloud_off_outlined, size: 18),
                  SizedBox(width: 8),
                  Expanded(child: Text(strings.cachedProductsNotice)),
                ],
              ),
            ),
          ),
        Expanded(
          child: catalog.products.isEmpty
              ? _EmptyCatalog(onRefresh: onRefresh, strings: strings)
              : RefreshIndicator(
                  onRefresh: onRefresh,
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    itemCount: catalog.products.length,
                    itemBuilder: (context, index) => _ProductCard(
                      product: catalog.products[index],
                      strings: strings,
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

class _EmptyCatalog extends StatelessWidget {
  const _EmptyCatalog({required this.onRefresh, required this.strings});

  final Future<void> Function() onRefresh;
  final AppLocalizations strings;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: 160),
          Center(child: Text(strings.noProductsAvailable)),
        ],
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.product, required this.strings});

  final DashboardProduct product;
  final AppLocalizations strings;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _ProductImage(url: product.thumbnail),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(product.description),
                  const SizedBox(height: 8),
                  Text(
                    strings.productPrice(product.price.toStringAsFixed(2)),
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductImage extends StatelessWidget {
  const _ProductImage({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) {
      return const SizedBox(
        width: 80,
        height: 80,
        child: Icon(Icons.image_not_supported_outlined),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.network(
        url,
        width: 80,
        height: 80,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            const SizedBox(width: 80, height: 80, child: Icon(Icons.image)),
      ),
    );
  }
}
