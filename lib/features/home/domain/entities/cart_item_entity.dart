import 'package:equatable/equatable.dart';
import 'package:fakahani/core/entities/product_entity.dart';

class CartItemEntity extends Equatable {
  CartItemEntity({
    required this.productEntity,
    this.count = 0,
  });

  final ProductEntity productEntity;
  int count;

  num calculateTotalPrice() {
    return productEntity.price * count;
  }

  num calculateTotalWeight() {
    return productEntity.uintAmount * count;
  }

  increaseQuantity() {
    count++;
  }

  decrementQuantity() {
    count--;
  }

  @override
  List<Object?> get props => [productEntity];
}
