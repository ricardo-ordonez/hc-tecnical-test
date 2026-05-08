import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';

class NetworkClient {
  NetworkClient._();

  static Dio createDio({required CacheOptions cacheOptions}) {
    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Accept': 'application/json',
        },
      ),
    );

    dio.interceptors.add(DioCacheInterceptor(options: cacheOptions));

    return dio;
  }

  static CacheOptions createCacheOptions({CacheStore? cacheStore}) {
    return CacheOptions(
      store: cacheStore ?? MemCacheStore(),
      policy: CachePolicy.forceCache,
      hitCacheOnErrorCodes: [401, 403],
      maxStale: const Duration(days: 1),
    );
  }
}