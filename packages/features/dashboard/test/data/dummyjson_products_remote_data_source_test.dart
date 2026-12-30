import 'dart:convert';
import 'dart:io';

import 'package:core_network/core_network.dart';
import 'package:feature_dashboard/src/data/dummyjson_products_remote_data_source.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late HttpServer server;
  final requestPaths = <String>[];

  setUpAll(() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      requestPaths.add(request.uri.path);
      request.response.headers.contentType = ContentType.json;
      request.response.write(
        jsonEncode({
          'products': [
            {
              'id': 42,
              'title': 'Desk lamp',
              'description': 'A warm reading light',
              'price': 24.5,
              'thumbnail': 'https://example.test/lamp.png',
            },
          ],
          'total': 1,
          'skip': 0,
          'limit': 30,
        }),
      );
      await request.response.close();
    });
  });

  tearDownAll(() async {
    await server.close(force: true);
  });

  test('requests the products endpoint and parses the response list', () async {
    final dataSource = DummyJsonProductsRemoteDataSource(
      ApiClient(baseUrl: 'http://${server.address.address}:${server.port}'),
    );

    final products = await dataSource.fetchProducts();

    expect(requestPaths, ['/products']);
    expect(products, hasLength(1));
    expect(products.single.id, 42);
    expect(products.single.title, 'Desk lamp');
  });
}
