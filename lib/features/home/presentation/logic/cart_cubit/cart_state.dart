// CartState
import 'package:fakahani/features/home/domain/entities/cart_entity.dart';
import 'package:fakahani/features/home/domain/entities/cart_item_entity.dart';

abstract class CartState {}

class CartInitial extends CartState {}

class CartLoading extends CartState {}

class CartUpdated extends CartState {
  CartUpdated(this.cartEntity);
  final CartEntity cartEntity;
}

class CartFetched extends CartState {
  CartFetched(this.cartEntity);
  final CartEntity cartEntity;
}

class CartItemUpdated extends CartState {
  CartItemUpdated(this.cartItemEntity);
  final CartItemEntity cartItemEntity;
}

class CartCleared extends CartState {}

class CartError extends CartState {
  CartError(this.message);
  final String message;
}

class CartIncreasedItem extends CartState {
  CartIncreasedItem(this.cartEntity);
  final CartEntity cartEntity;
}

class CartRemove extends CartState {
  CartRemove(this.cartEntity);
  final CartEntity cartEntity;
}

class CartDecreasedItem extends CartState {
  CartDecreasedItem(this.cartEntity);
  final CartEntity cartEntity;
}
