import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:technical_test/core/core/usecases/usecase.dart';
import 'package:technical_test/core/utils/result.dart';
import 'package:technical_test/features/cart/domain/entities/cart_item.dart';
import 'package:technical_test/features/cart/domain/usecases/add_to_cart.dart';
import 'package:technical_test/features/cart/domain/usecases/clear_cart.dart';
import 'package:technical_test/features/cart/domain/usecases/get_cart_items.dart';
import 'package:technical_test/features/cart/domain/usecases/remove_from_cart.dart';
import 'package:technical_test/features/cart/domain/usecases/update_cart_quantity.dart';
import 'package:technical_test/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:technical_test/features/product_search/domain/entities/product.dart';
import 'package:mocktail/mocktail.dart';

class MockGetCartItems extends Mock implements GetCartItems {}

class MockAddToCart extends Mock implements AddToCart {}

class MockRemoveFromCart extends Mock implements RemoveFromCart {}

class MockUpdateCartQuantity extends Mock implements UpdateCartQuantity {}

class MockClearCart extends Mock implements ClearCart {}

void main() {
  late MockGetCartItems mockGetCartItems;
  late MockAddToCart mockAddToCart;
  late MockRemoveFromCart mockRemoveFromCart;
  late MockUpdateCartQuantity mockUpdateCartQuantity;
  late MockClearCart mockClearCart;

  const tProduct = Product(
    id: '319486',
    displayName: 'Casco Amarillo Propack x 4 Und Rdl',
    imageUrl: 'https://media.falabella.com/sodimacCO/319486/public',
    price: 67900,
  );

  const tCartItem = CartItem(
    localId: 1,
    product: tProduct,
    quantity: 2,
  );

  setUp(() {
    mockGetCartItems = MockGetCartItems();
    mockAddToCart = MockAddToCart();
    mockRemoveFromCart = MockRemoveFromCart();
    mockUpdateCartQuantity = MockUpdateCartQuantity();
    mockClearCart = MockClearCart();
  });

  setUpAll(() {
    registerFallbackValue(const CartItem(product: tProduct));
    registerFallbackValue(0);
    registerFallbackValue(const UpdateQuantityParams(localId: 0, quantity: 0));
    registerFallbackValue(const NoParams());
  });

  CartBloc buildBloc() {
    return CartBloc(
      getCartItems: mockGetCartItems,
      addToCart: mockAddToCart,
      removeFromCart: mockRemoveFromCart,
      updateCartQuantity: mockUpdateCartQuantity,
      clearCart: mockClearCart,
    );
  }

  group('CartBloc', () {
    test('initial state is CartInitial', () {
      final bloc = buildBloc();
      expect(bloc.state, const CartInitial());
      bloc.close();
    });

    group('CartStarted', () {
      blocTest<CartBloc, CartState>(
        'emits [Loading, Loaded] when get cart items succeeds',
        build: () {
          when(() => mockGetCartItems(any()))
              .thenAnswer((_) async => const Success([tCartItem]));
          return buildBloc();
        },
        act: (bloc) => bloc.add(const CartStarted()),
        expect: () => [
          const CartLoading(),
          const CartLoaded(items: [tCartItem]),
        ],
      );

      blocTest<CartBloc, CartState>(
        'emits [Loading, Loaded] with empty list when cart is empty',
        build: () {
          when(() => mockGetCartItems(any()))
              .thenAnswer((_) async => const Success([]));
          return buildBloc();
        },
        act: (bloc) => bloc.add(const CartStarted()),
        expect: () => [
          const CartLoading(),
          const CartLoaded(items: []),
        ],
      );

      blocTest<CartBloc, CartState>(
        'emits [Loading, Error] when get cart items fails',
        build: () {
          when(() => mockGetCartItems(any()))
              .thenAnswer((_) async => const Error('Database error'));
          return buildBloc();
        },
        act: (bloc) => bloc.add(const CartStarted()),
        expect: () => [
          const CartLoading(),
          const CartError('Database error'),
        ],
      );
    });

    group('CartItemAdded', () {
      blocTest<CartBloc, CartState>(
        'emits [Loaded(processing), Loaded(items)] when add succeeds',
        build: () {
          when(() => mockAddToCart(any()))
              .thenAnswer((_) async => const Success(null));
          when(() => mockGetCartItems(any()))
              .thenAnswer((_) async => const Success([tCartItem]));
          return buildBloc();
        },
        seed: () => const CartLoaded(items: []),
        act: (bloc) => bloc.add(const CartItemAdded(tProduct, performHeavyOperation: false)),
        expect: () => [
          const CartLoaded(items: [], isProcessing: true),
          const CartLoaded(items: [tCartItem]),
        ],
      );

      blocTest<CartBloc, CartState>(
        'emits [Error] when add to cart fails',
        build: () {
          when(() => mockAddToCart(any()))
              .thenAnswer((_) async => const Error('Failed to add'));
          return buildBloc();
        },
        seed: () => const CartLoaded(items: []),
        act: (bloc) => bloc.add(const CartItemAdded(tProduct, performHeavyOperation: false)),
        expect: () => [
          const CartLoaded(items: [], isProcessing: true),
          const CartError('Failed to add'),
        ],
      );
    });

    group('CartItemRemoved', () {
      blocTest<CartBloc, CartState>(
        'emits [Loaded] with updated list when remove succeeds',
        build: () {
          when(() => mockRemoveFromCart(any()))
              .thenAnswer((_) async => const Success(null));
          when(() => mockGetCartItems(any()))
              .thenAnswer((_) async => const Success([]));
          return buildBloc();
        },
        seed: () => const CartLoaded(items: [tCartItem]),
        act: (bloc) => bloc.add(const CartItemRemoved(1)),
        expect: () => [
          const CartLoaded(items: []),
        ],
      );

      blocTest<CartBloc, CartState>(
        'emits [Error] when remove fails',
        build: () {
          when(() => mockRemoveFromCart(any()))
              .thenAnswer((_) async => const Error('Failed to remove'));
          return buildBloc();
        },
        seed: () => const CartLoaded(items: [tCartItem]),
        act: (bloc) => bloc.add(const CartItemRemoved(1)),
        expect: () => [
          const CartError('Failed to remove'),
        ],
      );
    });

    group('CartItemQuantityUpdated', () {
      blocTest<CartBloc, CartState>(
        'emits [Loaded] with updated quantity when update succeeds',
        build: () {
          final updatedItem = tCartItem.copyWith(quantity: 5);
          when(() => mockUpdateCartQuantity(any()))
              .thenAnswer((_) async => const Success(null));
          when(() => mockGetCartItems(any()))
              .thenAnswer((_) async => Success([updatedItem]));
          return buildBloc();
        },
        seed: () => const CartLoaded(items: [tCartItem]),
        act: (bloc) => bloc.add(
          const CartItemQuantityUpdated(localId: 1, quantity: 5),
        ),
        expect: () => [
          CartLoaded(items: [tCartItem.copyWith(quantity: 5)]),
        ],
        verify: (_) {
          verify(() => mockUpdateCartQuantity(
            const UpdateQuantityParams(localId: 1, quantity: 5),
          )).called(1);
        },
      );

      blocTest<CartBloc, CartState>(
        'emits [Error] when update fails',
        build: () {
          when(() => mockUpdateCartQuantity(any()))
              .thenAnswer((_) async => const Error('Update failed'));
          return buildBloc();
        },
        seed: () => const CartLoaded(items: [tCartItem]),
        act: (bloc) => bloc.add(
          const CartItemQuantityUpdated(localId: 1, quantity: 3),
        ),
        expect: () => [
          const CartError('Update failed'),
        ],
      );
    });

    group('CartCleared', () {
      blocTest<CartBloc, CartState>(
        'emits [Loaded(empty)] when clear succeeds',
        build: () {
          when(() => mockClearCart(any()))
              .thenAnswer((_) async => const Success(null));
          return buildBloc();
        },
        seed: () => const CartLoaded(items: [tCartItem]),
        act: (bloc) => bloc.add(const CartCleared()),
        expect: () => [
          const CartLoaded(items: []),
        ],
      );

      blocTest<CartBloc, CartState>(
        'emits [Error] when clear fails',
        build: () {
          when(() => mockClearCart(any()))
              .thenAnswer((_) async => const Error('Clear failed'));
          return buildBloc();
        },
        seed: () => const CartLoaded(items: [tCartItem]),
        act: (bloc) => bloc.add(const CartCleared()),
        expect: () => [
          const CartError('Clear failed'),
        ],
      );
    });
  });

  group('CartLoaded computed properties', () {
    test('totalItems sums all quantities', () {
      const item1 = CartItem(localId: 1, product: tProduct, quantity: 3);
      const item2 = CartItem(localId: 2, product: tProduct, quantity: 7);
      const state = CartLoaded(items: [item1, item2]);
      expect(state.totalItems, 10);
    });

    test('totalPrice sums all item totals', () {
      const item1 = CartItem(localId: 1, product: tProduct, quantity: 2);
      const state = CartLoaded(items: [item1]);
      expect(state.totalPrice, 67900 * 2);
    });

    test('totalItems is 0 when cart is empty', () {
      const state = CartLoaded(items: []);
      expect(state.totalItems, 0);
      expect(state.totalPrice, 0.0);
    });
  });
}