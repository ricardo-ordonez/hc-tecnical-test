import 'package:technical_test/core/core/usecases/usecase.dart';
import 'package:technical_test/core/utils/result.dart';
import 'package:technical_test/features/cart/domain/repositories/cart_repository.dart';

class RemoveFromCart extends UseCase<void, int> {
  final CartRepository repository;

  RemoveFromCart({required this.repository});

  @override
  Future<Result<void>> call(int params) {
    return repository.removeFromCart(params);
  }
}
