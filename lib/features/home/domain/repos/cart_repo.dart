import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/features/home/domain/entities/cart_entity.dart';
import 'package:fakahani/features/home/domain/entities/cart_item_entity.dart';

abstract class CartRepo {
  Future<void> addProductToCart(ProductEntity productEntity);

  /// Adds/merges one exact line (product + ripeness + unit).
  /// Default implementation merges into the stored cart and
  /// saves it whole, so existing implementations keep working.
  Future<void> addCartItem(CartItemEntity cartItemEntity) async {
    final current = await getCart();
    current.addCartItem(
      cartItemEntity.copyWithQuantity(cartItemEntity.quantity),
    );
    await saveCart(current);
  }

  Future<void> removeProductFromCart(CartItemEntity cartItemEntity);
  Future<CartEntity> getCart();
  Future<void> clearCart();
  Future<void> updateCartItemQuantity(CartItemEntity updatedItem);

  /// Persists a whole cart (used by reorder/basket merging).
  Future<void> saveCart(CartEntity cartEntity);
}
