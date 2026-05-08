import 'package:technical_test/core/error/exceptions.dart';
import 'package:technical_test/core/utils/result.dart';
import 'package:technical_test/features/cart/data/datasources/cart_local_datasource.dart';
import 'package:technical_test/features/cart/data/models/cart_item_model.dart';
import 'package:technical_test/features/cart/domain/entities/cart_item.dart';
import 'package:technical_test/features/cart/domain/repositories/cart_repository.dart';

class CartRepositoryImpl implements CartRepository {
  final CartLocalDataSource localDataSource;

  CartRepositoryImpl({required this.localDataSource});

  @override
  Future<Result<List<CartItem>>> getCartItems() async {
    try {
      final items = await localDataSource.getCartItems();
      return Success(items);
    } on CacheException catch (e) {
      return Error(e.message);
    }
  }

  @override
  Future<Result<void>> addToCart(CartItem item) async {
    try {
      final model = CartItemModel.fromEntity(item);
      await localDataSource.addToCart(model);
      return const Success(null);
    } on CacheException catch (e) {
      return Error(e.message);
    }
  }

  @override
  Future<Result<void>> removeFromCart(int localId) async {
    try {
      await localDataSource.removeFromCart(localId);
      return const Success(null);
    } on CacheException catch (e) {
      return Error(e.message);
    }
  }

  @override
  Future<Result<void>> updateQuantity(int localId, int quantity) async {
    try {
      await localDataSource.updateQuantity(localId, quantity);
      return const Success(null);
    } on CacheException catch (e) {
      return Error(e.message);
    }
  }

  @override
  Future<Result<void>> clearCart() async {
    try {
      await localDataSource.clearCart();
      return const Success(null);
    } on CacheException catch (e) {
      return Error(e.message);
    }
  }
}
