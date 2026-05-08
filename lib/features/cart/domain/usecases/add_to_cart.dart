import 'package:technical_test/core/core/usecases/usecase.dart';
import 'package:technical_test/core/utils/result.dart';
import 'package:technical_test/features/cart/domain/entities/cart_item.dart';
import 'package:technical_test/features/cart/domain/repositories/cart_repository.dart';

class AddToCart extends UseCase<void, CartItem> {
  final CartRepository repository;

  AddToCart({required this.repository});

  @override
  Future<Result<void>> call(CartItem params) {
    return repository.addToCart(params);
  }
}
