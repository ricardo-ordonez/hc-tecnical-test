import 'package:technical_test/core/core/usecases/usecase.dart';
import 'package:technical_test/core/utils/result.dart';
import 'package:technical_test/features/cart/domain/repositories/cart_repository.dart';

class ClearCart extends UseCase<void, NoParams> {
  final CartRepository repository;

  ClearCart({required this.repository});

  @override
  Future<Result<void>> call(NoParams params) {
    return repository.clearCart();
  }
}
