import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/features/home/domain/entities/cart_entity.dart';
import 'package:fakahani/features/home/domain/entities/cart_item_entity.dart';
import 'package:fakahani/features/home/domain/repos/cart_repo.dart';
import 'package:fakahani/features/home/presentation/logic/cart_cubit/cart_state.dart';

class CartCubit extends Cubit<CartState> {

  CartCubit(this.cartRepo) : super(CartInitial());
  final CartRepo cartRepo;

  CartEntity cartEntity = CartEntity([]);

  Future<void> addProduct(ProductEntity productEntity) async {
    if (cartEntity.isExist(productEntity)) {
      final cartItem = cartEntity.getCartItem(productEntity);
      cartItem?.increaseQuantity();
    } else {
      final cartItem = CartItemEntity(productEntity: productEntity);
      cartEntity.addCartItem(cartItem);
    }

    emit(CartUpdated(cartEntity));

    try {
      await cartRepo.addProductToCart(productEntity);
    } catch (_) {
      // Handle error if needed
    }
  }

  /// Adds [quantity] units at once (product details counter).
  /// The repo only knows how to add one unit or set an absolute
  /// quantity, so a brand-new item is created first and then
  /// set to the final quantity; an existing item is set
  /// directly. Local state updates immediately either way.
  Future<void> addProductWithQuantity(
    ProductEntity productEntity,
    int quantity,
  ) async {
    if (quantity <= 0) return;
    final existing = cartEntity.getCartItem(productEntity);
    final CartItemEntity item;
    if (existing != null) {
      existing.quantity += quantity;
      item = existing;
    } else {
      item = CartItemEntity(
        productEntity: productEntity,
        quantity: quantity,
      );
      cartEntity.addCartItem(item);
    }
    emit(CartUpdated(cartEntity));

    try {
      if (existing == null) {
        await cartRepo.addProductToCart(productEntity);
      }
      await cartRepo.updateCartItemQuantity(item);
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
    emit(CartLoading());
    try {
      cartEntity = await cartRepo.getCart();
      emit(CartFetched(cartEntity));
    } catch (e) {
      emit(CartError(e.toString()));
    }
  }

  /// Clears the whole cart locally first (so every counter and
  /// the wishlist sync immediately), then persists the empty
  /// cart through the existing repo call.
  Future<void> clearCart() async {
    if (cartEntity.cartItems.isEmpty) return;
    cartEntity.clear();
    emit(CartCleared());
    try {
      await cartRepo.clearCart();
    } catch (_) {
      // Local state already cleared; a failed remote clear is
      // reconciled on the next fetch.
    }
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
