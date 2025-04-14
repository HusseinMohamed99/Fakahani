import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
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
      cartItem?.increaseQuantity();
    } else {
      final cartItem = CartItemEntity(productEntity: productEntity, quantity: 1);
      cartEntity.addCartItem(cartItem);
    }

    emit(CartUpdated(cartEntity));

    try {
      await cartRepo.addProductToCart(productEntity);
    } catch (_) {
      // Handle error if needed
    }
  }

  Future<void> removeCartItem(CartItemEntity cartItemEntity) async {
    cartEntity.removeCartItem(cartItemEntity);
    emit(CartRemove(cartEntity));

    try {
      await cartRepo.removeProductFromCart(cartItemEntity);
    } catch (_) {
      // Handle error if needed
    }
  }

  Future<void> fetchCart() async {
    cartEntity = await cartRepo.getCart();
    emit(CartFetched(cartEntity));
  }

Future<void> increaseQuantity(CartItemEntity cartItemEntity) async {
  if (!cartEntity.isExist(cartItemEntity.productEntity)) return;

  final item = cartEntity.getCartItem(cartItemEntity.productEntity);
  item?.increaseQuantity();
  emit(CartIncreasedItem(cartEntity));

  try {
    await cartRepo.updateCartItemQuantity(item!);
  } catch (e) {
    // التعامل مع الخطأ إن احتجت
  }
}

Future<void> decreaseQuantity(CartItemEntity cartItemEntity) async {
  if (!cartEntity.isExist(cartItemEntity.productEntity)) return;

  final item = cartEntity.getCartItem(cartItemEntity.productEntity);
  if (item!.quantity > 1) {
    item.quantity--;
    emit(CartDecreasedItem(cartEntity));

    try {
      await cartRepo.updateCartItemQuantity(item);
    } catch (e) {
      // التعامل مع الخطأ إن احتجت
    }
  } else {
    await removeCartItem(item);
  }
}

int getQuantityOf(ProductEntity product) {
  final item = cartEntity.getCartItem(product);
  return item?.quantity ?? 0;
}
}
