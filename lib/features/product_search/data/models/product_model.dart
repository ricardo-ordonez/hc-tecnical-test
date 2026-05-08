import 'package:technical_test/features/product_search/domain/entities/product.dart';

class ProductModel extends Product {
  const ProductModel({
    required super.id,
    required super.displayName,
    required super.imageUrl,
    required super.price,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: (json['productId'] ?? '').toString(),
      displayName: (json['displayName'] ?? '').toString(),
      imageUrl: _extractImageUrl(json),
      price: _extractNormalPrice(json),
    );
  }

  static String _extractImageUrl(Map<String, dynamic> json) {
    final mediaUrls = json['mediaUrls'];
    if (mediaUrls is List && mediaUrls.isNotEmpty) {
      return mediaUrls.first.toString();
    }
    return '';
  }

  static double _extractNormalPrice(Map<String, dynamic> json) {
    final prices = json['prices'];
    if (prices is! List) return 0.0;

    for (final price in prices) {
      if (price is Map<String, dynamic> && price['type'] == 'NORMAL') {
        final raw = price['priceWithoutFormatting'];
        if (raw is num) return raw.toDouble();
      }
    }
    return 0.0;
  }
}
