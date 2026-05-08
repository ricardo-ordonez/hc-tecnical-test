import 'package:drift/drift.dart';

class CartItemsTable extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get productId => text()();

  TextColumn get displayName => text()();

  TextColumn get imageUrl => text()();

  RealColumn get price => real()();

  IntColumn get quantity => integer().withDefault(const Constant(1))();
}
