import 'package:technical_test/core/core/usecases/usecase.dart';
import 'package:technical_test/core/utils/result.dart';
import 'package:technical_test/features/cart/domain/entities/cart_item.dart';
import 'package:technical_test/features/cart/domain/repositories/cart_repository.dart';

class GetCartItems extends UseCase<List<CartItem>, NoParams> {
  final CartRepository repository;

  GetCartItems({required this.repository});

  @override
  Future<Result<List<CartItem>>> call(NoParams params) {
    return repository.getCartItems();
  }
}
