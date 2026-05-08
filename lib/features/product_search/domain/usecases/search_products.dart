import 'package:equatable/equatable.dart';
import 'package:technical_test/core/core/usecases/usecase.dart';
import 'package:technical_test/core/utils/result.dart';
import 'package:technical_test/features/product_search/domain/entities/search_result.dart';
import 'package:technical_test/features/product_search/domain/repositories/product_repository.dart';

class SearchProducts extends UseCase<SearchResult, SearchProductsParams> {
  final ProductRepository repository;

  SearchProducts({required this.repository});

  @override
  Future<Result<SearchResult>> call(SearchProductsParams params) {
    return repository.searchProducts(query: params.query, page: params.page);
  }
}

class SearchProductsParams extends Equatable {
  final String query;
  final int page;

  const SearchProductsParams({required this.query, this.page = 1});

  @override
  List<Object?> get props => [query, page];
}
