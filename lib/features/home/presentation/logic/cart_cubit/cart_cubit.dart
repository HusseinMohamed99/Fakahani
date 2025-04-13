import 'package:bloc/bloc.dart';
import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/features/home/domain/entities/cart_entity.dart';
import 'package:fakahani/features/home/domain/entities/cart_item_entity.dart';
import 'package:fakahani/features/home/domain/repos/cart_repo.dart';
import 'package:fakahani/features/home/presentation/logic/cart_cubit/cart_state.dart';

class CartCubit extends Cubit<CartState> {
  final CartRepo cartRepo;

  CartCubit(this.cartRepo) : super(CartInitial());

  CartEntity cartEntity = CartEntity([]);

  Future<void> addProduct(ProductEntity productEntity) async {
    if (cartEntity.isExist(productEntity)) {
      final cartItem = cartEntity.getCartItem(productEntity);
      cartItem.increaseQuantity();
    } else {
      final cartItem = CartItemEntity(productEntity: productEntity, quantity: 1);
      cartEntity.addCartItem(cartItem);
    }

    await cartRepo.addProductToCart(productEntity);
    emit(CartUpdated(cartEntity));
  }

  Future<void> removeCartItem(CartItemEntity cartItemEntity) async {
    cartEntity.removeCartItem(cartItemEntity);
    await cartRepo.removeProductFromCart(cartItemEntity);
    emit(CartUpdated(cartEntity));
  }

  Future<void> fetchCart() async {
    cartEntity = await cartRepo.getCart();
    emit(CartFetched(cartEntity));
  }

  void increaseQuantity(CartItemEntity cartItemEntity) {
    cartItemEntity.increaseQuantity();
    emit(CartItemUpdated(cartItemEntity));
  }

  void decreaseQuantity(CartItemEntity cartItemEntity) {
    if (cartItemEntity.quantity > 1) {
      cartItemEntity.quantity--;
      emit(CartItemUpdated(cartItemEntity));
    }
  }
}
