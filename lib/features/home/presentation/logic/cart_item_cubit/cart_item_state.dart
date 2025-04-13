import 'package:fakahani/features/home/domain/entities/cart_item_entity.dart';

// CartItemState
abstract class CartItemState {}

class CartItemInitial extends CartItemState {}
class CartItemUpdated extends CartItemState {
  final CartItemEntity cartItemEntity;
  CartItemUpdated(this.cartItemEntity);
}
class CartItemError extends CartItemState {
  final String message;
  CartItemError(this.message);
}