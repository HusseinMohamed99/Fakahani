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

  /// Adds a line, merging quantities when the exact line
  /// (product + ripeness + unit) is already in the cart.
  void addCartItem(CartItemEntity cartItemEntity) {
    final index = cartItems.indexWhere(
      (item) => item.sameLineAs(cartItemEntity),
    );

    if (index == -1) {
      cartItems.add(cartItemEntity);
    } else {
      cartItems[index].quantity += cartItemEntity.quantity;
    }
  }

  void removeCartItem(CartItemEntity cartItemEntity) {
    cartItems.removeWhere(
      (item) => item.sameLineAs(cartItemEntity),
    );
  }

  bool isExist(ProductEntity product) {
    return cartItems.any(
      (cartItem) => cartItem.productEntity == product,
    );
  }

  /// The line card counters act on: the default
  /// (ready-to-eat, default unit) line when present, else the
  /// first line of the product.
  CartItemEntity? getCartItem(ProductEntity product) {
    CartItemEntity? first;
    for (final item in cartItems) {
      if (item.productEntity != product) continue;
      first ??= item;
      if (item.lineKey ==
          CartItemEntity(productEntity: product).lineKey) {
        return item;
      }
    }
    return first;
  }

  /// The exact line matching [item]'s ripeness/unit, if any.
  CartItemEntity? getLine(CartItemEntity item) {
    for (final candidate in cartItems) {
      if (candidate.sameLineAs(item)) return candidate;
    }
    return null;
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

  /// Total quantity of [product] across all its lines
  /// (ripeness/unit variants included) for card counters.
  int getQuantity(ProductEntity product) {
    return cartItems
        .where((item) => item.productEntity == product)
        .fold(0, (sum, item) => sum + item.quantity);
  }
}
