import 'package:equatable/equatable.dart';
import 'package:technical_test/features/product_search/domain/entities/product.dart';

class CartItem extends Equatable {
  final int? localId;
  final Product product;
  final int quantity;

  const CartItem({
    this.localId,
    required this.product,
    this.quantity = 1,
  });

  double get totalPrice => product.price * quantity;

  CartItem copyWith({
    int? localId,
    Product? product,
    int? quantity,
  }) {
    return CartItem(
      localId: localId ?? this.localId,
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
    );
  }

  @override
  List<Object?> get props => [localId, product, quantity];
}