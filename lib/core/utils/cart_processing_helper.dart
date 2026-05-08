import 'package:flutter/foundation.dart';

class CartProcessingHelper {
  CartProcessingHelper._();

  static Future<void> performHeavyOperation(Map<String, dynamic> data) async {
    await compute(_heavyComputation, data);
  }
}

void _heavyComputation(Map<String, dynamic> data) {
  var result = 0.0;
  for (var i = 0; i < 5000000; i++) {
    result += (i * 0.001).remainder(1.0);
  }

  final price = data['price'] as double? ?? 0.0;
  final quantity = data['quantity'] as int? ?? 1;
  for (var i = 0; i < 1000; i++) {
    final _ = price * quantity * (1 + i / 1000);
  }
}