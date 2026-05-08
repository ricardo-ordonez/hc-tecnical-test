import 'package:flutter_test/flutter_test.dart';
import 'package:technical_test/core/error/exceptions.dart';
import 'package:technical_test/core/utils/result.dart';
import 'package:technical_test/features/product_search/data/datasources/product_remote_datasource.dart';
import 'package:technical_test/features/product_search/data/models/product_model.dart';
import 'package:technical_test/features/product_search/data/models/search_result_model.dart';
import 'package:technical_test/features/product_search/data/repositories/product_repository_impl.dart';
import 'package:technical_test/features/product_search/domain/entities/search_result.dart';
import 'package:mocktail/mocktail.dart';

class MockProductRemoteDataSource extends Mock
    implements ProductRemoteDataSource {}

void main() {
  late MockProductRemoteDataSource mockDataSource;
  late ProductRepositoryImpl repository;

  const tProductModel = ProductModel(
    id: '319486',
    displayName: 'Casco Amarillo',
    imageUrl: 'https://media.falabella.com/sodimacCO/319486/public',
    price: 67900,
  );

  const tSearchResultModel = SearchResultModel(
    products: [tProductModel],
    currentPage: 1,
    totalPages: 22,
  );

  setUp(() {
    mockDataSource = MockProductRemoteDataSource();
    repository = ProductRepositoryImpl(remoteDataSource: mockDataSource);
  });

  group('searchProducts', () {
    test('returns Success with SearchResult when datasource succeeds',
            () async {
          when(() => mockDataSource.searchProducts(
            query: any(named: 'query'),
            page: any(named: 'page'),
          )).thenAnswer((_) async => tSearchResultModel);

          final result = await repository.searchProducts(
            query: 'Cascos',
            page: 1,
          );

          expect(result, isA<Success<SearchResult>>());
          final data = (result as Success<SearchResult>).data;
          expect(data.products.length, 1);
          expect(data.currentPage, 1);
          expect(data.totalPages, 22);
          verify(() => mockDataSource.searchProducts(
            query: 'Cascos',
            page: 1,
          )).called(1);
        });

    test('returns Error when datasource throws ServerException', () async {
      when(() => mockDataSource.searchProducts(
        query: any(named: 'query'),
        page: any(named: 'page'),
      )).thenThrow(const ServerException('Network error'));

      final result = await repository.searchProducts(
        query: 'Cascos',
        page: 1,
      );

      expect(result, isA<Error<SearchResult>>());
      expect(
        (result as Error<SearchResult>).message,
        'Network error',
      );
    });

    test('returns Error when datasource throws unexpected exception',
            () async {
          when(() => mockDataSource.searchProducts(
            query: any(named: 'query'),
            page: any(named: 'page'),
          )).thenThrow(Exception('Unexpected'));

          final result = await repository.searchProducts(
            query: 'Cascos',
            page: 1,
          );

          expect(result, isA<Error<SearchResult>>());
        });
  });
}