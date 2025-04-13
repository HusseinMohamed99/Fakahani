import 'package:bloc/bloc.dart';
import 'package:fakahani/features/home/domain/entities/cart_item_entity.dart';
import 'package:fakahani/features/home/domain/repos/cart_repo.dart';
import 'package:fakahani/features/home/presentation/logic/cart_item_cubit/cart_item_state.dart';

// class CartItemCubit extends Cubit<CartItemState> {
//   final CartRepo cartRepo;

//   CartItemCubit(this.cartRepo) : super(CartItemInitial());

//   // تحديث عنصر في السلة
//   Future<void> updateCartItem(CartItemEntity cartItemEntity) async {
//     try {
//       await cartRepo.updateCartItem(cartItemEntity);
//       emit(CartItemUpdated(cartItemEntity));
//     } catch (e) {
//       emit(CartItemError("Failed to update cart item: $e"));
//     }
//   }
// }
