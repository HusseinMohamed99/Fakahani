import 'package:equatable/equatable.dart';
import 'package:fakahani/core/entities/product_entity.dart';

class CartItemEntity extends Equatable {
  CartItemEntity({required this.productEntity, this.quantity = 0});

  final ProductEntity productEntity;
  int quantity;

  num calculateTotalPrice() {
    return productEntity.price * quantity;
  }

  num calculateTotalWeight() {
    return productEntity.uintAmount * quantity;
  }

  increaseQuantity() {
    quantity++;
  }

  decrementQuantity() {
    quantity--;
  }

  @override
  List<Object?> get props => [productEntity];
}
