import 'package:fakahani/features/home/domain/entities/cart_item_entity.dart';

// CartItemState
abstract class CartItemState {}

class CartItemInitial extends CartItemState {}

class CartItemUpdated extends CartItemState {
  CartItemUpdated(this.cartItemEntity);
  final CartItemEntity cartItemEntity;
}

class CartItemError extends CartItemState {
  CartItemError(this.message);
  final String message;
}
