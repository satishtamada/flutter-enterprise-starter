import 'package:core_database/core_database.dart';
import 'package:core_network/core_network.dart';
import 'package:drift/native.dart';
import 'package:feature_dashboard/src/data/dashboard_repository_impl.dart';
import 'package:feature_dashboard/src/data/dummyjson_products_remote_data_source.dart';
import 'package:feature_dashboard/src/data/models/dashboard_product_dto.dart';
import 'package:feature_dashboard/src/data/sources/dashboard_products_local_data_source.dart';
import 'package:feature_dashboard/src/domain/dashboard_product.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase database;
  late DashboardProductsLocalDataSource localDataSource;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    localDataSource = DashboardProductsLocalDataSource(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('saves fresh API products and returns them as current', () async {
    final repository = DashboardRepositoryImpl(
      remoteDataSource: _FakeRemoteDataSource([_productDto(title: 'Fresh')]),
      localDataSource: localDataSource,
    );

    final catalog = await repository.loadProducts();

    expect(catalog.products.single.title, 'Fresh');
    expect(catalog.isStale, isFalse);
    expect((await localDataSource.readProducts()).single.title, 'Fresh');
  });

  test('returns cached products marked stale when the API fails', () async {
    await localDataSource.replaceProducts([_product(title: 'Cached')]);
    final repository = DashboardRepositoryImpl(
      remoteDataSource: _FakeRemoteDataSource(
        const [],
        error: const ApiException(),
      ),
      localDataSource: localDataSource,
    );

    final catalog = await repository.loadProducts();

    expect(catalog.products.single.title, 'Cached');
    expect(catalog.isStale, isTrue);
  });

  test('throws a typed failure when the API fails with no cache', () async {
    final repository = DashboardRepositoryImpl(
      remoteDataSource: _FakeRemoteDataSource(
        const [],
        error: const ApiException(),
      ),
      localDataSource: localDataSource,
    );

    await expectLater(
      repository.loadProducts(),
      throwsA(isA<DashboardProductsUnavailableException>()),
    );
  });

  test(
    'does not convert request cancellation into an offline fallback',
    () async {
      final repository = DashboardRepositoryImpl(
        remoteDataSource: _FakeRemoteDataSource(
          const [],
          error: const ApiException(isCancellation: true),
        ),
        localDataSource: localDataSource,
      );

      await expectLater(
        repository.loadProducts(),
        throwsA(
          isA<ApiException>().having(
            (error) => error.isCancellation,
            'isCancellation',
            isTrue,
          ),
        ),
      );
    },
  );
}

class _FakeRemoteDataSource implements DashboardProductsRemoteDataSource {
  const _FakeRemoteDataSource(this.products, {this.error});

  final List<DashboardProductDto> products;
  final ApiException? error;

  @override
  Future<List<DashboardProductDto>> fetchProducts() async {
    final error = this.error;
    if (error != null) throw error;
    return products;
  }
}

DashboardProductDto _productDto({required String title}) => DashboardProductDto(
  id: 1,
  title: title,
  description: 'Product description',
  price: 12.5,
  thumbnail: '',
);

DashboardProduct _product({required String title}) => DashboardProduct(
  id: 1,
  title: title,
  description: 'Product description',
  price: 12.5,
  thumbnail: '',
);
