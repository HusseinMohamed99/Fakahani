import 'package:fakahani/features/home/domain/entities/cart_item_entity.dart';

class CartEntity {
  CartEntity(this.cartItems);
  final List<CartItemEntity> cartItems;

  addCartItem(CartItemEntity cartItemEntity) {
    cartItems.add(cartItemEntity);
  }
}
