import 'dart:math';

import 'package:flutter/foundation.dart';

class CartProcessingHelper {
  CartProcessingHelper._();

  static void performHeavyOperationSync(Map<String, dynamic> data) {
    _heavyComputation(data);
  }

  static Future<void> performHeavyOperation(Map<String, dynamic> data) async {
    await compute(_heavyComputation, data);
  }
}

void _heavyComputation(Map<String, dynamic> data) {
  final price = data['price'] as double? ?? 0.0;
  final quantity = data['quantity'] as int? ?? 1;
  final random = Random(42);
  final records = <Map<String, dynamic>>[];

  for (var i = 0; i < 50000; i++) {
    final discount = random.nextDouble() * 0.5;
    const tax = 1.19;
    final basePrice = price * quantity;
    final finalPrice = basePrice * (1 - discount) * tax;

    records.add({
      'id': 'RECORD-${i.toString().padLeft(8, '0')}',
      'price': finalPrice,
      'hash': finalPrice.toStringAsFixed(10).hashCode,
    });
  }

  records.sort((a, b) =>
      (a['price'] as double).compareTo(b['price'] as double));

  var checksum = 0.0;
  for (final record in records) {
    checksum += (record['price'] as double).remainder(1.0);
    final hex = (record['hash'] as int).toRadixString(16);
    checksum += hex.length.toDouble();
  }

  for (var round = 0; round < 3; round++) {
    records.shuffle(random);
    records.sort((a, b) =>
        (a['hash'] as int).compareTo(b['hash'] as int));
  }
}
