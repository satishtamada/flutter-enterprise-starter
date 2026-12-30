import 'package:feature_dashboard/src/data/models/dashboard_product_dto.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('maps DummyJSON product fields to the dashboard model', () {
    final product = DashboardProductDto.fromJson({
      'id': 42,
      'title': 'Desk lamp',
      'description': 'A warm reading light',
      'price': 24.5,
      'thumbnail': 'https://example.test/lamp.png',
    });

    expect(product.id, 42);
    expect(product.title, 'Desk lamp');
    expect(product.description, 'A warm reading light');
    expect(product.price, 24.5);
    expect(product.thumbnail, 'https://example.test/lamp.png');
  });

  test('rejects product responses missing required fields', () {
    expect(
      () => DashboardProductDto.fromJson({'id': 42, 'title': 'Desk lamp'}),
      throwsFormatException,
    );
  });
}
