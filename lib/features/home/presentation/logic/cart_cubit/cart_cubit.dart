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

  // Add product to cart
  Future<void> addProduct(ProductEntity productEntity) async {
    final bool isProductExist = cartEntity.isExist(productEntity);

    if (isProductExist) {
      final cartItem = cartEntity.getCartItem(productEntity);
      cartItem.increaseQuantity();
    } else {
      final cartItem = CartItemEntity(
        productEntity: productEntity,
        quantity: 1,
      );
      cartEntity.addCartItem(cartItem);
    }

    // Save the updated cart entity to the repository or database
    await cartRepo.addProductToCart(productEntity);
    emit(CartUpdated(cartEntity));
  }

  // Remove product from cart
  Future<void> removeCartItem(CartItemEntity cartItemEntity) async {
    cartEntity.removeCartItem(cartItemEntity);

    // Remove the item from the repository or database
    await cartRepo.removeProductFromCart(cartItemEntity);
    emit(CartUpdated(cartEntity));
  }

  // Fetch current cart
  Future<void> fetchCart() async {
    cartEntity = await cartRepo.getCart();
    emit(CartFetched(cartEntity));
  }

  // Update cart item (e.g., change quantity)
  // void updateCartItem(CartItemEntity cartItemEntity) {
  //   cartEntity.updateCartItem(cartItemEntity);
  //   emit(CartItemUpdated(cartItemEntity));
  // }

  // Increase the quantity of a cart item
  void increaseQuantity(CartItemEntity cartItemEntity) {
    cartItemEntity.increaseQuantity();
    emit(CartItemUpdated(cartItemEntity));
  }

  // Decrease the quantity of a cart item
  void decreaseQuantity(CartItemEntity cartItemEntity) {
    if (cartItemEntity.quantity > 1) {
      // cartItemEntity.decreaseQuantity();
      emit(CartItemUpdated(cartItemEntity));
    }
  }
}
