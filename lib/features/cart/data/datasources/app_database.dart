import 'package:drift/drift.dart';
import 'package:technical_test/features/cart/data/datasources/cart_items_table.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [CartItemsTable], daos: [CartDao])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 1;
}

@DriftAccessor(tables: [CartItemsTable])
class CartDao extends DatabaseAccessor<AppDatabase> with _$CartDaoMixin {
  CartDao(super.db);

  Future<List<CartItemsTableData>> getAllCartItems() {
    return select(cartItemsTable).get();
  }

  Future<int> insertCartItem(CartItemsTableCompanion entry) {
    return into(cartItemsTable).insert(entry);
  }

  Future<bool> updateCartItem(CartItemsTableCompanion entry, int id) {
    return (update(cartItemsTable)..where((t) => t.id.equals(id)))
        .write(entry)
        .then((rows) => rows > 0);
  }

  Future<int> deleteCartItem(int id) {
    return (delete(cartItemsTable)..where((t) => t.id.equals(id))).go();
  }

  Future<int> clearAll() {
    return delete(cartItemsTable).go();
  }

  Future<CartItemsTableData?> findByProductId(String productId) {
    return (select(cartItemsTable)
      ..where((t) => t.productId.equals(productId)))
        .getSingleOrNull();
  }
}