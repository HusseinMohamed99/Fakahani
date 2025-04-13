import 'package:equatable/equatable.dart';
import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/features/home/data/model/cart_item_model.dart';

// class CartItemEntity extends Equatable {
//   CartItemEntity({required this.productEntity, this.quantity = 0});

//   final ProductEntity productEntity;
//   int quantity;

//   num calculateTotalPrice() {
//     return productEntity.price * quantity;
//   }

//   num calculateTotalWeight() {
//     return productEntity.uintAmount * quantity;
//   }

//   increaseQuantity() {
//     quantity++;
//   }

//   decrementQuantity() {
//     quantity--;
//   }

//   @override
//   List<Object?> get props => [productEntity, quantity];
// }


class CartItemEntity {
  final ProductEntity productEntity;
  int quantity;

  CartItemEntity({required this.productEntity, this.quantity = 1});

  // زيادة الكمية
  void increaseQuantity() {
    quantity++;
  }

  // حساب السعر الإجمالي لهذا المنتج بناءً على الكمية
  double calculateTotalPrice() {
    return productEntity.price * quantity.toDouble();
  }
}

