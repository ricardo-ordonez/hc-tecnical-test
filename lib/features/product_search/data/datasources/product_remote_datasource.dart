import 'package:dio/dio.dart';
import 'package:technical_test/core/constants/app_constants.dart';
import 'package:technical_test/core/error/exceptions.dart';
import 'package:technical_test/features/product_search/data/models/search_result_model.dart';


abstract class ProductRemoteDataSource {
  Future<SearchResultModel> searchProducts({
    required String query,
    required int page,
  });
}

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  final Dio dio;

  ProductRemoteDataSourceImpl({required this.dio});

  @override
  Future<SearchResultModel> searchProducts({
    required String query,
    required int page,
  }) async {
    try {
      final response = await dio.get(
        AppConstants.baseUrl,
        queryParameters: {
          'priceGroup': AppConstants.priceGroup,
          'q': query,
          'currentpage': page,
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        return SearchResultModel.fromJson(
          response.data as Map<String, dynamic>,
          requestedPage: page,
        );
      }

      throw const ServerException('Invalid response from server');
    } on DioException catch (e) {
      throw ServerException(
        e.response?.statusMessage ?? 'Network error occurred',
      );
    }
  }
}