import 'package:fakahani/core/entities/product_entity.dart';

class CartItemEntity {
  final ProductEntity productEntity;
  int quantity;

  CartItemEntity({required this.productEntity, this.quantity = 1});

  void increaseQuantity() => quantity++;

  double calculateTotalPrice() {
    return productEntity.price * quantity.toDouble();
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CartItemEntity &&
          runtimeType == other.runtimeType &&
          productEntity == other.productEntity;

  @override
  int get hashCode => productEntity.hashCode;
}
