import 'package:feature_dashboard/src/domain/dashboard_product.dart';

class DashboardProductDto {
  const DashboardProductDto({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.thumbnail,
  });

  factory DashboardProductDto.fromJson(Map<String, Object?> json) {
    final id = json['id'];
    final title = json['title'];
    final description = json['description'];
    final price = json['price'];
    final thumbnail = json['thumbnail'];

    if (id is! int ||
        title is! String ||
        description is! String ||
        price is! num ||
        thumbnail is! String) {
      throw const FormatException('Invalid product response.');
    }

    return DashboardProductDto(
      id: id,
      title: title,
      description: description,
      price: price.toDouble(),
      thumbnail: thumbnail,
    );
  }

  final int id;
  final String title;
  final String description;
  final double price;
  final String thumbnail;

  DashboardProduct toDomain() => DashboardProduct(
    id: id,
    title: title,
    description: description,
    price: price,
    thumbnail: thumbnail,
  );
}
