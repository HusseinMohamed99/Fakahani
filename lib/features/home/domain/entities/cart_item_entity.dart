import 'package:equatable/equatable.dart';
import 'package:fakahani/core/entities/product_entity.dart';

class CartItemEntity extends Equatable {
  final ProductEntity productEntity;
  int quantity;

  CartItemEntity({
    required this.productEntity,
    this.quantity = 1,
  });

  void increaseQuantity() => quantity++;

  double calculateTotalPrice() {
    return productEntity.price * quantity.toDouble();
  }

  @override
  List<Object?> get props => [productEntity];
}
