part of 'cart_bloc.dart';

sealed class CartEvent extends Equatable {
  const CartEvent();

  @override
  List<Object?> get props => [];
}

class CartStarted extends CartEvent {
  const CartStarted();
}

class CartItemAdded extends CartEvent {
  final Product product;
  final bool performHeavyOperation;

  const CartItemAdded(this.product, {this.performHeavyOperation = false});

  @override
  List<Object?> get props => [product];
}

class CartItemRemoved extends CartEvent {
  final int localId;

  const CartItemRemoved(this.localId);

  @override
  List<Object?> get props => [localId];
}

class CartItemQuantityUpdated extends CartEvent {
  final int localId;
  final int quantity;

  const CartItemQuantityUpdated({
    required this.localId,
    required this.quantity,
  });

  @override
  List<Object?> get props => [localId, quantity];
}

class CartCleared extends CartEvent {
  const CartCleared();
}
