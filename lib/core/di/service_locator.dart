import 'dart:io';

import 'package:drift/native.dart';
import 'package:get_it/get_it.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:technical_test/core/network/network_client.dart';
import 'package:technical_test/features/cart/data/datasources/app_database.dart';
import 'package:technical_test/features/cart/data/datasources/cart_local_datasource.dart';
import 'package:technical_test/features/cart/data/repositories/cart_repository_impl.dart';
import 'package:technical_test/features/cart/domain/repositories/cart_repository.dart';
import 'package:technical_test/features/cart/domain/usecases/add_to_cart.dart';
import 'package:technical_test/features/cart/domain/usecases/clear_cart.dart';
import 'package:technical_test/features/cart/domain/usecases/get_cart_items.dart';
import 'package:technical_test/features/cart/domain/usecases/remove_from_cart.dart';
import 'package:technical_test/features/cart/domain/usecases/update_cart_quantity.dart';
import 'package:technical_test/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:technical_test/features/cart/presentation/bloc/performance_toggle_cubit.dart';
import 'package:technical_test/features/product_search/data/datasources/product_remote_datasource.dart';
import 'package:technical_test/features/product_search/data/repositories/product_repository_impl.dart';
import 'package:technical_test/features/product_search/domain/repositories/product_repository.dart';
import 'package:technical_test/features/product_search/domain/usecases/search_products.dart';
import 'package:technical_test/features/product_search/presentation/bloc/product_search_bloc.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  _initNetwork();
  await _initDatabase();
  _initDataSources();
  _initRepositories();
  _initUseCases();
  _initBlocs();
}

void _initNetwork() {
  final cacheOptions = NetworkClient.createCacheOptions();
  final dio = NetworkClient.createDio(cacheOptions: cacheOptions);
  sl.registerLazySingleton(() => dio);
}

Future<void> _initDatabase() async {
  final dbFolder = await getApplicationDocumentsDirectory();
  final file = File(p.join(dbFolder.path, 'homecenter.sqlite'));
  final database = AppDatabase(NativeDatabase.createInBackground(file));

  sl.registerLazySingleton<AppDatabase>(() => database);
  sl.registerLazySingleton<CartDao>(() => CartDao(sl<AppDatabase>()));
}

void _initDataSources() {
  sl.registerLazySingleton<ProductRemoteDataSource>(
    () => ProductRemoteDataSourceImpl(dio: sl()),
  );
  sl.registerLazySingleton<CartLocalDataSource>(
    () => CartLocalDataSourceImpl(cartDao: sl()),
  );
}

void _initRepositories() {
  sl.registerLazySingleton<ProductRepository>(
    () => ProductRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<CartRepository>(
    () => CartRepositoryImpl(localDataSource: sl()),
  );
}

void _initUseCases() {
  sl.registerLazySingleton(() => SearchProducts(repository: sl()));
  sl.registerLazySingleton(() => GetCartItems(repository: sl()));
  sl.registerLazySingleton(() => AddToCart(repository: sl()));
  sl.registerLazySingleton(() => RemoveFromCart(repository: sl()));
  sl.registerLazySingleton(() => UpdateCartQuantity(repository: sl()));
  sl.registerLazySingleton(() => ClearCart(repository: sl()));
}

void _initBlocs() {
  sl.registerFactory(() => ProductSearchBloc(searchProducts: sl()));
  sl.registerFactory(
    () => CartBloc(
      getCartItems: sl(),
      addToCart: sl(),
      removeFromCart: sl(),
      updateCartQuantity: sl(),
      clearCart: sl(),
    ),
  );
  sl.registerFactory(() => PerformanceToggleCubit());
}
