import 'package:drift/drift.dart';
import 'package:technical_test/features/cart/data/datasources/app_database.dart';
import 'package:technical_test/features/cart/domain/entities/cart_item.dart';
import 'package:technical_test/features/product_search/domain/entities/product.dart';

class CartItemModel extends CartItem {
  const CartItemModel({super.localId, required super.product, super.quantity});

  factory CartItemModel.fromDrift(CartItemsTableData entry) {
    return CartItemModel(
      localId: entry.id,
      product: Product(
        id: entry.productId,
        displayName: entry.displayName,
        imageUrl: entry.imageUrl,
        price: entry.price,
      ),
      quantity: entry.quantity,
    );
  }

  factory CartItemModel.fromEntity(CartItem item) {
    return CartItemModel(
      localId: item.localId,
      product: item.product,
      quantity: item.quantity,
    );
  }

  CartItemsTableCompanion toDriftCompanion() {
    return CartItemsTableCompanion(
      productId: Value(product.id),
      displayName: Value(product.displayName),
      imageUrl: Value(product.imageUrl),
      price: Value(product.price),
      quantity: Value(quantity),
    );
  }
}
