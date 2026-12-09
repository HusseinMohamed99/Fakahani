import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/features/home/domain/entities/cart_entity.dart';
import 'package:fakahani/features/home/domain/entities/cart_item_entity.dart';

abstract class CartRepo {
  Future<void> addProductToCart(ProductEntity productEntity);
  Future<void> removeProductFromCart(CartItemEntity cartItemEntity);
  Future<CartEntity> getCart();
  Future<void> clearCart();
  Future<void> updateCartItemQuantity(CartItemEntity updatedItem);

  /// Persists a whole cart (used by reorder merging).
  Future<void> saveCart(CartEntity cartEntity);
}
