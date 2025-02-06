import 'package:bloc/bloc.dart';
import 'package:fakahani/features/home/presentation/logic/cubit/cart_state.dart';

class CartCubit extends Cubit<CartState> {
  CartCubit() : super(CartInitial());
}
