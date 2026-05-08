import 'package:technical_test/core/error/exceptions.dart';
import 'package:technical_test/core/utils/result.dart';
import 'package:technical_test/features/product_search/data/datasources/product_remote_datasource.dart';
import 'package:technical_test/features/product_search/domain/entities/search_result.dart';
import 'package:technical_test/features/product_search/domain/repositories/product_repository.dart';

class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDataSource remoteDataSource;

  ProductRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Result<SearchResult>> searchProducts({
    required String query,
    required int page,
  }) async {
    try {
      final result = await remoteDataSource.searchProducts(
        query: query,
        page: page,
      );
      return Success(result);
    } on ServerException catch (e) {
      return Error(e.message);
    } catch (e) {
      return Error(e.toString());
    }
  }
}
