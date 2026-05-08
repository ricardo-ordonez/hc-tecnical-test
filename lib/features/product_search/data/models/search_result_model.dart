import 'package:technical_test/core/constants/app_constants.dart';
import 'package:technical_test/features/product_search/data/models/product_model.dart';
import 'package:technical_test/features/product_search/domain/entities/search_result.dart';

class SearchResultModel extends SearchResult {
  const SearchResultModel({
    required super.products,
    required super.currentPage,
    required super.totalPages,
  });

  factory SearchResultModel.fromJson(
    Map<String, dynamic> json, {
    required int requestedPage,
  }) {
    final data = json['data'] as Map<String, dynamic>? ?? {};
    final results = data['results'] as List? ?? [];
    final pagination = data['pagination'] as Map<String, dynamic>? ?? {};

    final products = results
        .whereType<Map<String, dynamic>>()
        .map((item) => ProductModel.fromJson(item))
        .toList();

    final count = pagination['count'] as int? ?? 0;
    final perPage = pagination['perPage'] as int? ?? AppConstants.pageSize;
    final totalPages = perPage > 0 ? (count / perPage).ceil() : 1;

    return SearchResultModel(
      products: products,
      currentPage: requestedPage,
      totalPages: totalPages,
    );
  }
}
