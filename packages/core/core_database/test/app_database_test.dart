import 'package:core_database/core_database.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  test('stores and reads cached products', () async {
    const product = ProductCacheItem(
      id: 1,
      title: 'Desk lamp',
      description: 'A warm reading light',
      price: 24.5,
      thumbnail: 'https://example.test/lamp.png',
    );

    await database.replaceCachedProducts([product]);

    final storedProducts = await database.readCachedProducts();
    expect(storedProducts, hasLength(1));
    expect(storedProducts.single.id, product.id);
    expect(storedProducts.single.title, product.title);
    expect(storedProducts.single.description, product.description);
    expect(storedProducts.single.price, product.price);
    expect(storedProducts.single.thumbnail, product.thumbnail);
  });

  test('replaces the full cached product collection', () async {
    const original = ProductCacheItem(
      id: 1,
      title: 'Original',
      description: 'Old product',
      price: 10,
      thumbnail: '',
    );
    const replacement = ProductCacheItem(
      id: 2,
      title: 'Replacement',
      description: 'New product',
      price: 20,
      thumbnail: '',
    );

    await database.replaceCachedProducts([original]);
    await database.replaceCachedProducts([replacement]);

    final storedProducts = await database.readCachedProducts();
    expect(storedProducts, hasLength(1));
    expect(storedProducts.single.id, replacement.id);
    expect(storedProducts.single.title, replacement.title);
  });

  test('reads cached products in their saved display order', () async {
    const second = ProductCacheItem(
      id: 2,
      title: 'Second',
      description: 'Second in the list',
      price: 20,
      thumbnail: '',
    );
    const first = ProductCacheItem(
      id: 1,
      title: 'First',
      description: 'First in the list',
      price: 10,
      thumbnail: '',
    );

    await database.replaceCachedProducts([second, first]);

    expect((await database.readCachedProducts()).map((product) => product.id), [
      2,
      1,
    ]);
  });
}
