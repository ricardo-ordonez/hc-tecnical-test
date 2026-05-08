import 'package:equatable/equatable.dart';

class Product extends Equatable {
  final String id;
  final String displayName;
  final String imageUrl;
  final double price;

  const Product({
    required this.id,
    required this.displayName,
    required this.imageUrl,
    required this.price,
  });

  @override
  List<Object?> get props => [id, displayName, imageUrl, price];
}
