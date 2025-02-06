import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/features/home/domain/entities/cart_item_entity.dart';

class CartEntity {
  CartEntity(this.cartItems);
  final List<CartItemEntity> cartItems;

  addCartItem(CartItemEntity cartItemEntity) {
    cartItems.add(cartItemEntity);
  }

  removeCartItem(CartItemEntity cartItemEntity) {
    cartItems.remove(cartItemEntity);
  }

  bool isExist(ProductEntity product) {
    for (var cartItem in cartItems) {
      if (cartItem.productEntity == product) {
        return true;
      }
    }
    return false;
  }

  CartItemEntity getCartItem(ProductEntity product) {
    for (var cartItem in cartItems) {
      if (cartItem.productEntity == product) {
        return cartItem;
      }
    }
    return CartItemEntity(
      productEntity: product,
      count: 1,
    );
  }

  num calculateTotalPrice() {
    double totalPrice = 0;
    for (var cartItem in cartItems) {
      totalPrice += cartItem.calculateTotalPrice();
    }

    // Format the total price to 2 decimal places
    totalPrice = double.parse(totalPrice.toStringAsFixed(2));

    return totalPrice % 1 == 0 ? totalPrice.toInt().toDouble() : totalPrice;
  }
}
