import 'package:technical_test/core/utils/result.dart';
import 'package:technical_test/features/cart/domain/entities/cart_item.dart';

abstract class CartRepository {
  Future<Result<List<CartItem>>> getCartItems();

  Future<Result<void>> addToCart(CartItem item);

  Future<Result<void>> removeFromCart(int localId);

  Future<Result<void>> updateQuantity(int localId, int quantity);

  Future<Result<void>> clearCart();
}
