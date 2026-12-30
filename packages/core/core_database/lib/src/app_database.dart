import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

class CachedProducts extends Table {
  IntColumn get id => integer()();

  TextColumn get title => text()();

  TextColumn get description => text()();

  RealColumn get price => real()();

  TextColumn get thumbnail => text()();

  IntColumn get sortOrder => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class ProductCacheItem {
  const ProductCacheItem({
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

@DriftDatabase(tables: [CachedProducts])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'flutter_enterprise_starter'));

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;

  Future<List<ProductCacheItem>> readCachedProducts() async {
    final rows = await (select(
      cachedProducts,
    )..orderBy([(product) => OrderingTerm.asc(product.sortOrder)])).get();
    return rows
        .map(
          (row) => ProductCacheItem(
            id: row.id,
            title: row.title,
            description: row.description,
            price: row.price,
            thumbnail: row.thumbnail,
          ),
        )
        .toList(growable: false);
  }

  Future<void> replaceCachedProducts(Iterable<ProductCacheItem> products) {
    return transaction(() async {
      await delete(cachedProducts).go();
      await batch((batch) {
        batch.insertAll(
          cachedProducts,
          products.indexed
              .map(
                (entry) => CachedProductsCompanion.insert(
                  id: Value(entry.$2.id),
                  title: entry.$2.title,
                  description: entry.$2.description,
                  price: entry.$2.price,
                  thumbnail: entry.$2.thumbnail,
                  sortOrder: entry.$1,
                ),
              )
              .toList(growable: false),
        );
      });
    });
  }
}
