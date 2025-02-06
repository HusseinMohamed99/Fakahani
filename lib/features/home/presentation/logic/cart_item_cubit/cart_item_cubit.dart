import 'package:bloc/bloc.dart';
import 'package:fakahani/features/home/domain/entities/cart_item_entity.dart';
import 'package:fakahani/features/home/presentation/logic/cart_item_cubit/cart_item_state.dart';

class CartItemCubit extends Cubit<CartItemState> {
  CartItemCubit() : super(CartItemInitial());

  void updateCartItem(CartItemEntity cartItemEntity) {
    emit(CartItemUpdated(cartItemEntity));
  }
}
