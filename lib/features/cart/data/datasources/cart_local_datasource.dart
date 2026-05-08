import 'package:drift/drift.dart';
import 'package:technical_test/core/error/exceptions.dart';
import 'package:technical_test/features/cart/data/datasources/app_database.dart';
import 'package:technical_test/features/cart/data/models/cart_item_model.dart';

abstract class CartLocalDataSource {
  Future<List<CartItemModel>> getCartItems();

  Future<int> addToCart(CartItemModel item);

  Future<void> removeFromCart(int localId);

  Future<void> updateQuantity(int localId, int quantity);

  Future<void> clearCart();
}

class CartLocalDataSourceImpl implements CartLocalDataSource {
  final CartDao cartDao;

  CartLocalDataSourceImpl({required this.cartDao});

  @override
  Future<List<CartItemModel>> getCartItems() async {
    try {
      final entries = await cartDao.getAllCartItems();
      return entries.map((e) => CartItemModel.fromDrift(e)).toList();
    } catch (e) {
      throw CacheException('Failed to get cart items: $e');
    }
  }

  @override
  Future<int> addToCart(CartItemModel item) async {
    try {
      final existing = await cartDao.findByProductId(item.product.id);
      if (existing != null) {
        final newQuantity = existing.quantity + item.quantity;
        await cartDao.updateCartItem(
          CartItemsTableCompanion(quantity: Value(newQuantity)),
          existing.id,
        );
        return existing.id;
      }
      return await cartDao.insertCartItem(item.toDriftCompanion());
    } catch (e) {
      throw CacheException('Failed to add to cart: $e');
    }
  }

  @override
  Future<void> removeFromCart(int localId) async {
    try {
      await cartDao.deleteCartItem(localId);
    } catch (e) {
      throw CacheException('Failed to remove from cart: $e');
    }
  }

  @override
  Future<void> updateQuantity(int localId, int quantity) async {
    try {
      await cartDao.updateCartItem(
        CartItemsTableCompanion(quantity: Value(quantity)),
        localId,
      );
    } catch (e) {
      throw CacheException('Failed to update quantity: $e');
    }
  }

  @override
  Future<void> clearCart() async {
    try {
      await cartDao.clearAll();
    } catch (e) {
      throw CacheException('Failed to clear cart: $e');
    }
  }
}
