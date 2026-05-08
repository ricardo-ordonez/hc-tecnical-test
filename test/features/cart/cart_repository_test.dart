import 'package:flutter_test/flutter_test.dart';
import 'package:technical_test/core/error/exceptions.dart';
import 'package:technical_test/core/utils/result.dart';
import 'package:technical_test/features/cart/data/datasources/cart_local_datasource.dart';
import 'package:technical_test/features/cart/data/models/cart_item_model.dart';
import 'package:technical_test/features/cart/data/repositories/cart_repository_impl.dart';
import 'package:technical_test/features/cart/domain/entities/cart_item.dart';
import 'package:technical_test/features/product_search/domain/entities/product.dart';
import 'package:mocktail/mocktail.dart';

class MockCartLocalDataSource extends Mock implements CartLocalDataSource {}

void main() {
  late MockCartLocalDataSource mockDataSource;
  late CartRepositoryImpl repository;

  const tProduct = Product(
    id: '319486',
    displayName: 'Casco Amarillo',
    imageUrl: 'https://media.falabella.com/sodimacCO/319486/public',
    price: 67900,
  );

  const tCartItemModel = CartItemModel(
    localId: 1,
    product: tProduct,
    quantity: 2,
  );

  const tCartItem = CartItem(
    product: tProduct,
    quantity: 1,
  );

  setUp(() {
    mockDataSource = MockCartLocalDataSource();
    repository = CartRepositoryImpl(localDataSource: mockDataSource);
  });

  setUpAll(() {
    registerFallbackValue(const CartItemModel(product: tProduct));
  });

  group('getCartItems', () {
    test('returns Success with list when datasource succeeds', () async {
      when(() => mockDataSource.getCartItems())
          .thenAnswer((_) async => [tCartItemModel]);

      final result = await repository.getCartItems();

      expect(result, isA<Success<List<CartItem>>>());
      final data = (result as Success<List<CartItem>>).data;
      expect(data.length, 1);
      expect(data.first.product.id, '319486');
    });

    test('returns Success with empty list when cart is empty', () async {
      when(() => mockDataSource.getCartItems())
          .thenAnswer((_) async => []);

      final result = await repository.getCartItems();

      expect(result, isA<Success<List<CartItem>>>());
      expect((result as Success<List<CartItem>>).data, isEmpty);
    });

    test('returns Error when datasource throws CacheException', () async {
      when(() => mockDataSource.getCartItems())
          .thenThrow(const CacheException('DB read failed'));

      final result = await repository.getCartItems();

      expect(result, isA<Error<List<CartItem>>>());
      expect(
        (result as Error<List<CartItem>>).message,
        'DB read failed',
      );
    });
  });

  group('addToCart', () {
    test('returns Success when datasource adds successfully', () async {
      when(() => mockDataSource.addToCart(any()))
          .thenAnswer((_) async => 1);

      final result = await repository.addToCart(tCartItem);

      expect(result, isA<Success<void>>());
      verify(() => mockDataSource.addToCart(any())).called(1);
    });

    test('returns Error when datasource throws CacheException', () async {
      when(() => mockDataSource.addToCart(any()))
          .thenThrow(const CacheException('Insert failed'));

      final result = await repository.addToCart(tCartItem);

      expect(result, isA<Error<void>>());
      expect((result as Error<void>).message, 'Insert failed');
    });
  });

  group('removeFromCart', () {
    test('returns Success when datasource removes successfully', () async {
      when(() => mockDataSource.removeFromCart(any()))
          .thenAnswer((_) async {});

      final result = await repository.removeFromCart(1);

      expect(result, isA<Success<void>>());
      verify(() => mockDataSource.removeFromCart(1)).called(1);
    });

    test('returns Error when datasource throws CacheException', () async {
      when(() => mockDataSource.removeFromCart(any()))
          .thenThrow(const CacheException('Delete failed'));

      final result = await repository.removeFromCart(1);

      expect(result, isA<Error<void>>());
      expect((result as Error<void>).message, 'Delete failed');
    });
  });

  group('updateQuantity', () {
    test('returns Success when datasource updates successfully', () async {
      when(() => mockDataSource.updateQuantity(any(), any()))
          .thenAnswer((_) async {});

      final result = await repository.updateQuantity(1, 5);

      expect(result, isA<Success<void>>());
      verify(() => mockDataSource.updateQuantity(1, 5)).called(1);
    });

    test('returns Error when datasource throws CacheException', () async {
      when(() => mockDataSource.updateQuantity(any(), any()))
          .thenThrow(const CacheException('Update failed'));

      final result = await repository.updateQuantity(1, 5);

      expect(result, isA<Error<void>>());
      expect((result as Error<void>).message, 'Update failed');
    });
  });

  group('clearCart', () {
    test('returns Success when datasource clears successfully', () async {
      when(() => mockDataSource.clearCart())
          .thenAnswer((_) async {});

      final result = await repository.clearCart();

      expect(result, isA<Success<void>>());
      verify(() => mockDataSource.clearCart()).called(1);
    });

    test('returns Error when datasource throws CacheException', () async {
      when(() => mockDataSource.clearCart())
          .thenThrow(const CacheException('Clear failed'));

      final result = await repository.clearCart();

      expect(result, isA<Error<void>>());
      expect((result as Error<void>).message, 'Clear failed');
    });
  });
}