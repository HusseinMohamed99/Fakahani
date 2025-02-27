import 'package:equatable/equatable.dart';
import 'package:fakahani/core/entities/product_entity.dart';

class CartItemEntity extends Equatable {
  const CartItemEntity({required this.productEntity, required this.count});

  final ProductEntity productEntity;
  final int count;

  CartItemEntity copyWith({ProductEntity? productEntity, int? count}) {
    return CartItemEntity(
      productEntity: productEntity ?? this.productEntity,
      count: count ?? this.count,
    );
  }

  num calculateTotalPrice() {
    return productEntity.price * count;
  }

  num calculateTotalWeight() {
    return productEntity.uintAmount * count;
  }

  CartItemEntity increaseQuantity() {
    return copyWith(count: count + 1);
  }

  CartItemEntity decrementQuantity() {
    return copyWith(count: count > 0 ? count - 1 : 0);
  }

  @override
  List<Object?> get props => [productEntity, count];
}
