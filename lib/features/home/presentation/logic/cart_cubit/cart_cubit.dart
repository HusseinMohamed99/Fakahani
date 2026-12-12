import 'package:bloc/bloc.dart';
import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/entities/product_options.dart';
import 'package:fakahani/features/home/domain/entities/cart_entity.dart';
import 'package:fakahani/features/home/domain/entities/cart_item_entity.dart';
import 'package:fakahani/features/home/domain/entities/weekly_basket.dart';
import 'package:fakahani/features/home/domain/repos/cart_repo.dart';
import 'package:fakahani/features/home/presentation/logic/cart_cubit/cart_state.dart';

class CartCubit extends Cubit<CartState> {
  CartCubit(this.cartRepo) : super(CartInitial());
  final CartRepo cartRepo;

  CartEntity cartEntity = CartEntity([]);

  Future<void> addProduct(ProductEntity productEntity) async {
    await addProductWithQuantity(productEntity, 1);
  }

  /// Adds [quantity] units of one exact line (product +
  /// [ripeness] + [unit] at [unitPrice]); defaults keep the
  /// historic behaviour. Local state updates immediately,
  /// then the merged line is persisted.
  Future<void> addProductWithQuantity(
    ProductEntity productEntity,
    int quantity, {
    RipenessChoice ripeness = RipenessChoice.readyToEat,
    ProductUnit? unit,
    double? unitPrice,
  }) async {
    if (quantity <= 0) return;
    final line = CartItemEntity(
      productEntity: productEntity,
      quantity: quantity,
      ripeness: ripeness,
      unit: unit,
      unitPrice: unitPrice,
    );
    // Stock cap: adding beyond known stock (or an
    // out-of-stock product) adds only what exists.
    final added = cartEntity.addCartItem(line);
    if (added <= 0) return;
    emit(CartUpdated(cartEntity));

    try {
      await cartRepo.addCartItem(line);
    } catch (_) {
      // Local state already updated; reconciled on next fetch.
    }
  }

  /// Adds a whole weekly basket, merging quantities into
  /// matching lines, then persists the cart whole. Returns
  /// the quantity added.
  Future<int> addBasket(ResolvedBasket basket) async {
    if (basket.isEmpty) return 0;
    final result = mergeBasketIntoCart(current: cartEntity, basket: basket);
    cartEntity = result.cart;
    emit(CartUpdated(cartEntity));
    try {
      await cartRepo.saveCart(cartEntity);
    } catch (_) {
      // Local state already updated; reconciled on next fetch.
    }
    return result.addedQuantity;
  }

  /// Merges shared-cart lines into the personal cart
  /// (Stage 5 family cart), respecting stock caps, then
  /// persists. Returns the quantity actually added.
  Future<int> mergeItems(List<CartItemEntity> items) async {
    var added = 0;
    for (final item in items) {
      added += cartEntity.addCartItem(item.copyWithQuantity(item.quantity));
    }
    if (added > 0) {
      emit(CartUpdated(cartEntity));
      try {
        await cartRepo.saveCart(cartEntity);
      } catch (_) {
        // Local state already updated; reconciled on fetch.
      }
    }
    return added;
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
    final item = cartEntity.getLine(cartItemEntity);
    if (item == null || !item.canIncrease) return;
    item.increaseQuantity();
    emit(CartIncreasedItem(cartEntity));

    try {
      await cartRepo.updateCartItemQuantity(item);
    } catch (_) {
      // Local state already updated.
    }
  }

  Future<void> decreaseQuantity(CartItemEntity cartItemEntity) async {
    final item = cartEntity.getLine(cartItemEntity);
    if (item == null) return;
    if (item.quantity > 1) {
      item.quantity--;
      emit(CartDecreasedItem(cartEntity));

      try {
        await cartRepo.updateCartItemQuantity(item);
      } catch (_) {
        // Local state already updated.
      }
    } else {
      await removeCartItem(item);
    }
  }

  /// Total across every line of the product (card counters).
  int getQuantityOf(ProductEntity product) {
    return cartEntity.getQuantity(product);
  }

  /// Quantity of one exact line (cart rows).
  int getLineQuantity(CartItemEntity item) {
    return cartEntity.getLine(item)?.quantity ?? 0;
  }
}
