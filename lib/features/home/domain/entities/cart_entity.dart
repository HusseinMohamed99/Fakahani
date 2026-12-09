import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/features/home/domain/entities/cart_item_entity.dart';

class CartEntity {
  CartEntity(this.cartItems);

  /// Fixed cash-on-delivery fee, shown in every breakdown.
  static const double deliveryFee = 60;

  /// No minimum-order rule exists in the app today, so this is
  /// disabled (0): the breakdown stays honest and checkout is
  /// never blocked by an invented threshold.
  static const double minOrderAmount = 0;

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

  double get subtotal => calculateTotalPrice();

  double get totalWithDelivery =>
      cartItems.isEmpty ? 0 : subtotal + deliveryFee;

  bool get meetsMinimumOrder =>
      minOrderAmount <= 0 || subtotal >= minOrderAmount;

  int get totalQuantity =>
      cartItems.fold(0, (sum, item) => sum + item.quantity);

  int getQuantity(ProductEntity product) {
    final item = cartItems.firstWhere(
      (item) => item.productEntity == product,
      orElse: () => CartItemEntity(productEntity: product, quantity: 0),
    );
    return item.quantity;
  }
}
