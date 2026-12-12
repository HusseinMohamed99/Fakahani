import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/features/home/domain/entities/cart_item_entity.dart';

class CartEntity {
  CartEntity(this.cartItems);

  /// Cash-on-delivery fee, shown in every breakdown.
  static const double deliveryFee = 60;

  /// Orders at or above this subtotal (EGP) deliver free —
  /// unless a discount coupon is used, then the fee applies.
  static const double freeDeliveryThreshold = 1500;

  /// [freeThreshold] overrides the standard threshold for
  /// loyalty tiers (gold: 1,000 EGP). A coupon always cancels
  /// free delivery, at every tier.
  static double deliveryFeeFor({
    required double subtotal,
    bool hasCoupon = false,
    double? freeThreshold,
  }) {
    if (subtotal <= 0) return 0;
    if (!hasCoupon && subtotal >= (freeThreshold ?? freeDeliveryThreshold)) {
      return 0;
    }
    return deliveryFee;
  }

  /// Historic constant kept for compatibility; the real
  /// minimum lives in Remote Config (`min_order_egp`).
  static const double minOrderAmount = 0;

  /// (`min_order_egp`, default 0 = no minimum); these helpers
  /// only do the math for a given minimum.
  static double remainingForMinimum({
    required double subtotal,
    required double minOrderEgp,
  }) {
    if (minOrderEgp <= 0 || subtotal >= minOrderEgp) return 0;
    return double.parse((minOrderEgp - subtotal).toStringAsFixed(2));
  }

  static bool meetsMinimum({
    required double subtotal,
    required double minOrderEgp,
  }) => remainingForMinimum(subtotal: subtotal, minOrderEgp: minOrderEgp) == 0;

  final List<CartItemEntity> cartItems;

  /// Adds a line, merging quantities when the exact line
  /// (product + ripeness + unit) is already in the cart.
  /// Quantity is capped at known stock; an out-of-stock
  /// product (stock 0) is never added. Unknown stock is
  /// unlimited. Returns the quantity actually added.
  int addCartItem(CartItemEntity cartItemEntity) {
    final index = cartItems.indexWhere(
      (item) => item.sameLineAs(cartItemEntity),
    );
    if (index == -1) {
      final allowed = cartItemEntity.clampToStock();
      if (allowed <= 0) return 0;
      cartItems.add(cartItemEntity);
      return allowed;
    }
    final existing = cartItems[index];
    final before = existing.quantity;
    existing.quantity += cartItemEntity.quantity;
    existing.clampToStock();
    return existing.quantity - before;
  }

  /// Lines whose quantity exceeds known stock (stock dropped
  /// after adding, or a restored cart). Checkout surfaces
  /// these instead of silently ordering what is not there.
  List<CartItemEntity> get overStockLines => cartItems
      .where((item) => item.stockCap != null && item.quantity > item.stockCap!)
      .toList();

  bool get hasOutOfStockLine => cartItems.any((item) => item.isOutOfStock);

  void removeCartItem(CartItemEntity cartItemEntity) {
    cartItems.removeWhere((item) => item.sameLineAs(cartItemEntity));
  }

  bool isExist(ProductEntity product) {
    return cartItems.any((cartItem) => cartItem.productEntity == product);
  }

  /// The line card counters act on: the default
  /// (ready-to-eat, default unit) line when present, else the
  /// first line of the product.
  CartItemEntity? getCartItem(ProductEntity product) {
    CartItemEntity? first;
    for (final item in cartItems) {
      if (item.productEntity != product) continue;
      first ??= item;
      if (item.lineKey == CartItemEntity(productEntity: product).lineKey) {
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
      cartItems.isEmpty ? 0 : subtotal + deliveryFeeFor(subtotal: subtotal);

  bool get meetsMinimumOrder => true;

  bool meetsMinimumOrderFor(double minOrderEgp) =>
      meetsMinimum(subtotal: subtotal, minOrderEgp: minOrderEgp);

  double remainingForMinimumOrder(double minOrderEgp) =>
      remainingForMinimum(subtotal: subtotal, minOrderEgp: minOrderEgp);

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
