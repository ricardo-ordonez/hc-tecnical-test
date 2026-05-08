import 'package:equatable/equatable.dart';
import 'package:technical_test/core/core/usecases/usecase.dart';
import 'package:technical_test/core/utils/result.dart';
import 'package:technical_test/features/cart/domain/repositories/cart_repository.dart';

class UpdateCartQuantity extends UseCase<void, UpdateQuantityParams> {
  final CartRepository repository;

  UpdateCartQuantity({required this.repository});

  @override
  Future<Result<void>> call(UpdateQuantityParams params) {
    return repository.updateQuantity(params.localId, params.quantity);
  }
}

class UpdateQuantityParams extends Equatable {
  final int localId;
  final int quantity;

  const UpdateQuantityParams({required this.localId, required this.quantity});

  @override
  List<Object?> get props => [localId, quantity];
}
