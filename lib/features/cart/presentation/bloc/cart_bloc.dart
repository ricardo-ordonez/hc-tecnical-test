import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:technical_test/core/core/usecases/usecase.dart';
import 'package:technical_test/core/utils/cart_processing_helper.dart';
import 'package:technical_test/core/utils/result.dart';
import 'package:technical_test/features/cart/domain/entities/cart_item.dart';
import 'package:technical_test/features/cart/domain/usecases/add_to_cart.dart';
import 'package:technical_test/features/cart/domain/usecases/clear_cart.dart';
import 'package:technical_test/features/cart/domain/usecases/get_cart_items.dart';
import 'package:technical_test/features/cart/domain/usecases/remove_from_cart.dart';
import 'package:technical_test/features/cart/domain/usecases/update_cart_quantity.dart';
import 'package:technical_test/features/product_search/domain/entities/product.dart';

part 'cart_event.dart';

part 'cart_state.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  final GetCartItems getCartItems;
  final AddToCart addToCart;
  final RemoveFromCart removeFromCart;
  final UpdateCartQuantity updateCartQuantity;
  final ClearCart clearCart;

  CartBloc({
    required this.getCartItems,
    required this.addToCart,
    required this.removeFromCart,
    required this.updateCartQuantity,
    required this.clearCart,
  }) : super(const CartInitial()) {
    on<CartStarted>(_onCartStarted);
    on<CartItemAdded>(_onCartItemAdded);
    on<CartItemRemoved>(_onCartItemRemoved);
    on<CartItemQuantityUpdated>(_onCartItemQuantityUpdated);
    on<CartCleared>(_onCartCleared);
  }

  Future<void> _onCartStarted(
    CartStarted event,
    Emitter<CartState> emit,
  ) async {
    emit(const CartLoading());
    await _reloadCart(emit);
  }

  Future<void> _onCartItemAdded(
    CartItemAdded event,
    Emitter<CartState> emit,
  ) async {
    final currentState = state;
    if (currentState is CartLoaded) {
      emit(currentState.copyWith(isProcessing: true));
    }

    final heavyOperationData = {'price': event.product.price, 'quantity': 1};
    if (event.performHeavyOperation) {
      CartProcessingHelper.performHeavyOperationSync(heavyOperationData);
    } else {
      await CartProcessingHelper.performHeavyOperation(heavyOperationData);
    }

    final item = CartItem(product: event.product);
    final result = await addToCart(item);

    switch (result) {
      case Success():
        await _reloadCart(emit);
      case Error(:final message):
        emit(CartError(message));
    }
  }

  Future<void> _onCartItemRemoved(
    CartItemRemoved event,
    Emitter<CartState> emit,
  ) async {
    final result = await removeFromCart(event.localId);

    switch (result) {
      case Success():
        await _reloadCart(emit);
      case Error(:final message):
        emit(CartError(message));
    }
  }

  Future<void> _onCartItemQuantityUpdated(
    CartItemQuantityUpdated event,
    Emitter<CartState> emit,
  ) async {
    if (event.quantity <= 0) {
      add(CartItemRemoved(event.localId));
      return;
    }

    final params = UpdateQuantityParams(
      localId: event.localId,
      quantity: event.quantity,
    );
    final result = await updateCartQuantity(params);

    switch (result) {
      case Success():
        await _reloadCart(emit);
      case Error(:final message):
        emit(CartError(message));
    }
  }

  Future<void> _onCartCleared(
    CartCleared event,
    Emitter<CartState> emit,
  ) async {
    final result = await clearCart(const NoParams());

    switch (result) {
      case Success():
        emit(const CartLoaded(items: []));
      case Error(:final message):
        emit(CartError(message));
    }
  }

  Future<void> _reloadCart(Emitter<CartState> emit) async {
    final result = await getCartItems(const NoParams());

    switch (result) {
      case Success(:final data):
        emit(CartLoaded(items: data));
      case Error(:final message):
        emit(CartError(message));
    }
  }
}
