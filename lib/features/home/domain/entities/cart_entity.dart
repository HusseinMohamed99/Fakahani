import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/features/home/domain/entities/cart_item_entity.dart';

class CartEntity {
  CartEntity(this.cartItems);

  final List<CartItemEntity> cartItems;

  void addCartItem(CartItemEntity cartItemEntity) {
    final existingItem = cartItems.firstWhere(
      (item) => item.productEntity == cartItemEntity.productEntity,
      orElse:
          () => CartItemEntity(
            productEntity: cartItemEntity.productEntity,
            quantity: 0,
          ),
    );

    if (existingItem.quantity == 0) {
      cartItems.add(cartItemEntity);
    } else {
      existingItem.increaseQuantity();
    }
  }

  void removeCartItem(CartItemEntity cartItemEntity) {
    cartItems.removeWhere(
      (item) => item.productEntity == cartItemEntity.productEntity,
    );
  }

  bool isExist(ProductEntity product) {
    return cartItems.any(
      (cartItem) => cartItem.productEntity.code == product.code,
    );
  }

  CartItemEntity getCartItem(ProductEntity product) {
    return cartItems.firstWhere(
      (cartItem) => cartItem.productEntity == product,
      orElse: () => CartItemEntity(productEntity: product, quantity: 1),
    );
  }

  double calculateTotalPrice() {
    double totalPrice = 0;
    for (var cartItem in cartItems) {
      totalPrice += cartItem.calculateTotalPrice();
    }
    totalPrice = double.parse(totalPrice.toStringAsFixed(2));
    return totalPrice % 1 == 0 ? totalPrice.toInt().toDouble() : totalPrice;
  }

  void clear() {
    cartItems.clear();
  }
}
