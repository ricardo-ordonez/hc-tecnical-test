part of 'product_search_bloc.dart';

sealed class ProductSearchEvent extends Equatable {
  const ProductSearchEvent();

  @override
  List<Object?> get props => [];
}

class SearchQueryChanged extends ProductSearchEvent {
  final String query;

  const SearchQueryChanged(this.query);

  @override
  List<Object?> get props => [query];
}

class SearchSubmitted extends ProductSearchEvent {
  final String query;

  const SearchSubmitted(this.query);

  @override
  List<Object?> get props => [query];
}

class NextPageRequested extends ProductSearchEvent {
  const NextPageRequested();
}

class SearchCleared extends ProductSearchEvent {
  const SearchCleared();
}
