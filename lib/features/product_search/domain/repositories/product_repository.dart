import 'package:technical_test/core/utils/result.dart';
import 'package:technical_test/features/product_search/domain/entities/search_result.dart';

abstract class ProductRepository {
  Future<Result<SearchResult>> searchProducts({
    required String query,
    required int page,
  });
}
