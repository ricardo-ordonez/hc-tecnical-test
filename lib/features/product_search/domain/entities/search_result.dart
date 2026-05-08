import 'package:equatable/equatable.dart';
import 'package:technical_test/features/product_search/domain/entities/product.dart';

class SearchResult extends Equatable {
  final List<Product> products;
  final int currentPage;
  final int totalPages;

  const SearchResult({
    required this.products,
    required this.currentPage,
    required this.totalPages,
  });

  bool get hasNextPage => currentPage < totalPages;

  @override
  List<Object?> get props => [products, currentPage, totalPages];
}
