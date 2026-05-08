part of 'product_search_bloc.dart';

sealed class ProductSearchState extends Equatable {
  const ProductSearchState();

  @override
  List<Object?> get props => [];
}

class ProductSearchInitial extends ProductSearchState {
  const ProductSearchInitial();
}

class ProductSearchLoading extends ProductSearchState {
  const ProductSearchLoading();
}

class ProductSearchLoaded extends ProductSearchState {
  final List<Product> products;
  final String query;
  final int currentPage;
  final int totalPages;
  final bool isLoadingMore;

  const ProductSearchLoaded({
    required this.products,
    required this.query,
    required this.currentPage,
    required this.totalPages,
    this.isLoadingMore = false,
  });

  bool get hasNextPage => currentPage < totalPages;

  ProductSearchLoaded copyWith({
    List<Product>? products,
    String? query,
    int? currentPage,
    int? totalPages,
    bool? isLoadingMore,
  }) {
    return ProductSearchLoaded(
      products: products ?? this.products,
      query: query ?? this.query,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }

  @override
  List<Object?> get props => [
    products,
    query,
    currentPage,
    totalPages,
    isLoadingMore,
  ];
}

class ProductSearchError extends ProductSearchState {
  final String message;

  const ProductSearchError(this.message);

  @override
  List<Object?> get props => [message];
}
