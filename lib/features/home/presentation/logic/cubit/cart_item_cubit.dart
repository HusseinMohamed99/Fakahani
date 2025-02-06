import 'package:bloc/bloc.dart';
import 'package:fakahani/features/home/presentation/logic/cubit/cart_item_state.dart';

class CartItemCubit extends Cubit<CartItemState> {
  CartItemCubit() : super(CartItemInitial());
}
