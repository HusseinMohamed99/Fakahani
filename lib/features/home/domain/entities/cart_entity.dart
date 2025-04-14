import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/features/home/domain/entities/cart_item_entity.dart';

class CartEntity {
  CartEntity(this.cartItems);

  final List<CartItemEntity> cartItems;

  void addCartItem(CartItemEntity cartItemEntity) {
    final index = cartItems.indexWhere(
      (item) => item.productEntity == cartItemEntity.productEntity,
    );

    if (index == -1) {
      cartItems.add(cartItemEntity);
    } else {
      cartItems[index].increaseQuantity();
    }
  }

  void removeCartItem(CartItemEntity cartItemEntity) {
    cartItems.removeWhere(
      (item) => item.productEntity == cartItemEntity.productEntity,
    );
  }

  bool isExist(ProductEntity product) {
    return cartItems.any(
      (cartItem) => cartItem.productEntity == product,
    );
  }

CartItemEntity? getCartItem(ProductEntity product) {
  try {
    return cartItems.firstWhere(
      (item) => item.productEntity == product,
    );
  } catch (_) {
    return null;
  }
}


  double calculateTotalPrice() {
    final total = cartItems.fold<double>(
      0,
      (sum, item) => sum + item.calculateTotalPrice(),
    );
    final fixed = double.parse(total.toStringAsFixed(2));
    return fixed % 1 == 0 ? fixed.toInt().toDouble() : fixed;
  }

  void clear() {
    cartItems.clear();
  }

  int getQuantity(ProductEntity product) {
    final item = cartItems.firstWhere(
      (item) => item.productEntity == product,
      orElse: () => CartItemEntity(productEntity: product, quantity: 0),
    );
    return item.quantity;
  }
}
