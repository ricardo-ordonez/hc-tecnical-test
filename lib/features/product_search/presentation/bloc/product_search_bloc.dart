import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:stream_transform/stream_transform.dart';
import 'package:technical_test/core/utils/result.dart';
import 'package:technical_test/features/product_search/domain/entities/product.dart';
import 'package:technical_test/features/product_search/domain/usecases/search_products.dart';

part 'product_search_event.dart';
part 'product_search_state.dart';

const _debounceDuration = Duration(milliseconds: 400);

EventTransformer<T> _debounce<T>(Duration duration) {
  return (events, mapper) => events.debounce(duration).switchMap(mapper);
}

class ProductSearchBloc extends Bloc<ProductSearchEvent, ProductSearchState> {
  final SearchProducts searchProducts;

  ProductSearchBloc({required this.searchProducts})
    : super(const ProductSearchInitial()) {
    on<SearchQueryChanged>(
      _onSearchQueryChanged,
      transformer: _debounce(_debounceDuration),
    );
    on<SearchSubmitted>(_onSearchSubmitted);
    on<NextPageRequested>(_onNextPageRequested);
    on<SearchCleared>(_onSearchCleared);
  }

  Future<void> _onSearchQueryChanged(
    SearchQueryChanged event,
    Emitter<ProductSearchState> emit,
  ) async {
    final query = event.query.trim();
    if (query.isEmpty) {
      emit(const ProductSearchInitial());
      return;
    }
    await _performSearch(query: query, page: 1, emit: emit);
  }

  Future<void> _onSearchSubmitted(
    SearchSubmitted event,
    Emitter<ProductSearchState> emit,
  ) async {
    final query = event.query.trim();
    if (query.isEmpty) return;
    await _performSearch(query: query, page: 1, emit: emit);
  }

  Future<void> _onNextPageRequested(
    NextPageRequested event,
    Emitter<ProductSearchState> emit,
  ) async {
    final currentState = state;
    if (currentState is! ProductSearchLoaded) return;
    if (!currentState.hasNextPage || currentState.isLoadingMore) return;

    emit(currentState.copyWith(isLoadingMore: true));

    final nextPage = currentState.currentPage + 1;
    final result = await searchProducts(
      SearchProductsParams(query: currentState.query, page: nextPage),
    );

    switch (result) {
      case Success(:final data):
        final allProducts = [...currentState.products, ...data.products];
        emit(
          currentState.copyWith(
            products: allProducts,
            currentPage: data.currentPage,
            totalPages: data.totalPages,
            isLoadingMore: false,
          ),
        );
      case Error(:final message):
        emit(currentState.copyWith(isLoadingMore: false));
        addError(message);
    }
  }

  void _onSearchCleared(SearchCleared event, Emitter<ProductSearchState> emit) {
    emit(const ProductSearchInitial());
  }

  Future<void> _performSearch({
    required String query,
    required int page,
    required Emitter<ProductSearchState> emit,
  }) async {
    emit(const ProductSearchLoading());

    final result = await searchProducts(
      SearchProductsParams(query: query, page: page),
    );

    switch (result) {
      case Success(:final data):
        emit(
          ProductSearchLoaded(
            products: data.products,
            query: query,
            currentPage: data.currentPage,
            totalPages: data.totalPages,
          ),
        );
      case Error(:final message):
        emit(ProductSearchError(message));
    }
  }
}
