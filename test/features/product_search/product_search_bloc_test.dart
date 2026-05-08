import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:technical_test/core/utils/result.dart';
import 'package:technical_test/features/product_search/domain/entities/product.dart';
import 'package:technical_test/features/product_search/domain/entities/search_result.dart';
import 'package:technical_test/features/product_search/domain/usecases/search_products.dart';
import 'package:technical_test/features/product_search/presentation/bloc/product_search_bloc.dart';
import 'package:mocktail/mocktail.dart';

class MockSearchProducts extends Mock implements SearchProducts {}

void main() {
  late MockSearchProducts mockSearchProducts;

  const tProduct = Product(
    id: '319486',
    displayName: 'Casco Amarillo Propack x 4 Und Rdl',
    imageUrl: 'https://media.falabella.com/sodimacCO/319486/public',
    price: 67900,
  );

  const tProduct2 = Product(
    id: '689684',
    displayName: 'X6und Casco Luminer Blanco Steelpro',
    imageUrl: 'https://media.falabella.com/sodimacCO/689684/public',
    price: 271900,
  );

  const tSearchResult = SearchResult(
    products: [tProduct],
    currentPage: 1,
    totalPages: 3,
  );

  const tSearchResultPage2 = SearchResult(
    products: [tProduct2],
    currentPage: 2,
    totalPages: 3,
  );

  const tEmptyResult = SearchResult(
    products: [],
    currentPage: 1,
    totalPages: 1,
  );

  setUp(() {
    mockSearchProducts = MockSearchProducts();
  });

  setUpAll(() {
    registerFallbackValue(const SearchProductsParams(query: ''));
  });

  ProductSearchBloc buildBloc() {
    return ProductSearchBloc(searchProducts: mockSearchProducts);
  }

  group('ProductSearchBloc', () {
    test('initial state is ProductSearchInitial', () {
      final bloc = buildBloc();
      expect(bloc.state, const ProductSearchInitial());
      bloc.close();
    });

    group('SearchSubmitted', () {
      blocTest<ProductSearchBloc, ProductSearchState>(
        'emits [Loading, Loaded] when search succeeds',
        build: () {
          when(() => mockSearchProducts(any()))
              .thenAnswer((_) async => const Success(tSearchResult));
          return buildBloc();
        },
        act: (bloc) => bloc.add(const SearchSubmitted('Cascos')),
        expect: () => [
          const ProductSearchLoading(),
          const ProductSearchLoaded(
            products: [tProduct],
            query: 'Cascos',
            currentPage: 1,
            totalPages: 3,
          ),
        ],
        verify: (_) {
          verify(() => mockSearchProducts(
            const SearchProductsParams(query: 'Cascos', page: 1),
          )).called(1);
        },
      );

      blocTest<ProductSearchBloc, ProductSearchState>(
        'emits [Loading, Error] when search fails',
        build: () {
          when(() => mockSearchProducts(any()))
              .thenAnswer((_) async => const Error('Network error occurred'));
          return buildBloc();
        },
        act: (bloc) => bloc.add(const SearchSubmitted('Cascos')),
        expect: () => [
          const ProductSearchLoading(),
          const ProductSearchError('Network error occurred'),
        ],
      );

      blocTest<ProductSearchBloc, ProductSearchState>(
        'emits [Loading, Loaded] with empty list when no results',
        build: () {
          when(() => mockSearchProducts(any()))
              .thenAnswer((_) async => const Success(tEmptyResult));
          return buildBloc();
        },
        act: (bloc) => bloc.add(const SearchSubmitted('xyznotfound')),
        expect: () => [
          const ProductSearchLoading(),
          const ProductSearchLoaded(
            products: [],
            query: 'xyznotfound',
            currentPage: 1,
            totalPages: 1,
          ),
        ],
      );

      blocTest<ProductSearchBloc, ProductSearchState>(
        'does nothing when query is empty',
        build: () => buildBloc(),
        act: (bloc) => bloc.add(const SearchSubmitted('')),
        expect: () => [],
      );

      blocTest<ProductSearchBloc, ProductSearchState>(
        'does nothing when query is only whitespace',
        build: () => buildBloc(),
        act: (bloc) => bloc.add(const SearchSubmitted('   ')),
        expect: () => [],
      );
    });

    group('NextPageRequested', () {
      blocTest<ProductSearchBloc, ProductSearchState>(
        'appends products when next page succeeds',
        build: () {
          when(() => mockSearchProducts(any()))
              .thenAnswer((_) async => const Success(tSearchResultPage2));
          return buildBloc();
        },
        seed: () => const ProductSearchLoaded(
          products: [tProduct],
          query: 'Cascos',
          currentPage: 1,
          totalPages: 3,
        ),
        act: (bloc) => bloc.add(const NextPageRequested()),
        expect: () => [
          const ProductSearchLoaded(
            products: [tProduct],
            query: 'Cascos',
            currentPage: 1,
            totalPages: 3,
            isLoadingMore: true,
          ),
          const ProductSearchLoaded(
            products: [tProduct, tProduct2],
            query: 'Cascos',
            currentPage: 2,
            totalPages: 3,
          ),
        ],
        verify: (_) {
          verify(() => mockSearchProducts(
            const SearchProductsParams(query: 'Cascos', page: 2),
          )).called(1);
        },
      );

      blocTest<ProductSearchBloc, ProductSearchState>(
        'does nothing when already on last page',
        build: () => buildBloc(),
        seed: () => const ProductSearchLoaded(
          products: [tProduct],
          query: 'Cascos',
          currentPage: 3,
          totalPages: 3,
        ),
        act: (bloc) => bloc.add(const NextPageRequested()),
        expect: () => [],
      );

      blocTest<ProductSearchBloc, ProductSearchState>(
        'does nothing when already loading more',
        build: () => buildBloc(),
        seed: () => const ProductSearchLoaded(
          products: [tProduct],
          query: 'Cascos',
          currentPage: 1,
          totalPages: 3,
          isLoadingMore: true,
        ),
        act: (bloc) => bloc.add(const NextPageRequested()),
        expect: () => [],
      );

      blocTest<ProductSearchBloc, ProductSearchState>(
        'reverts isLoadingMore on error',
        build: () {
          when(() => mockSearchProducts(any()))
              .thenAnswer((_) async => const Error('Server error'));
          return buildBloc();
        },
        seed: () => const ProductSearchLoaded(
          products: [tProduct],
          query: 'Cascos',
          currentPage: 1,
          totalPages: 3,
        ),
        act: (bloc) => bloc.add(const NextPageRequested()),
        expect: () => [
          const ProductSearchLoaded(
            products: [tProduct],
            query: 'Cascos',
            currentPage: 1,
            totalPages: 3,
            isLoadingMore: true,
          ),
          const ProductSearchLoaded(
            products: [tProduct],
            query: 'Cascos',
            currentPage: 1,
            totalPages: 3,
            isLoadingMore: false,
          ),
        ],
      );
    });

    group('SearchCleared', () {
      blocTest<ProductSearchBloc, ProductSearchState>(
        'emits [Initial] when search is cleared',
        build: () => buildBloc(),
        seed: () => const ProductSearchLoaded(
          products: [tProduct],
          query: 'Cascos',
          currentPage: 1,
          totalPages: 3,
        ),
        act: (bloc) => bloc.add(const SearchCleared()),
        expect: () => [const ProductSearchInitial()],
      );
    });
  });
}