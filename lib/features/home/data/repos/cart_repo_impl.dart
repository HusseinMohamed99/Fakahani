import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/entities/product_options.dart';
import 'package:fakahani/core/helpers/functions/get_user.dart';
import 'package:fakahani/core/networking/firebase/database_service.dart';
import 'package:fakahani/features/home/domain/entities/cart_entity.dart';
import 'package:fakahani/features/home/domain/entities/cart_item_entity.dart';
import 'package:fakahani/features/home/domain/repos/cart_repo.dart';

class CartRepoImpl extends CartRepo {
  CartRepoImpl({required this.databaseServices});
  final DatabaseServices databaseServices;

  @override
  Future<void> addProductToCart(ProductEntity productEntity) async {
    await addCartItem(CartItemEntity(productEntity: productEntity));
  }

  @override
  Future<void> removeProductFromCart(
    CartItemEntity cartItemEntity,
  ) async {
    final CartEntity currentCart = await _getCartFromDatabase();
    currentCart.removeCartItem(cartItemEntity);
    await _saveCartToDatabase(currentCart);
  }

  @override
  Future<CartEntity> getCart() async {
    return _getCartFromDatabase();
  }

  Future<CartEntity> _getCartFromDatabase() async {
    final result = await databaseServices.getData(
      path: 'cart',
      documentID: getUser().uId,
    );

    if (result == null || result is! Map || result['cartItems'] == null) {
      return CartEntity([]);
    }

    final rawItems = result['cartItems'];
    if (rawItems is! List) return CartEntity([]);

    final cartEntities = <CartItemEntity>[];
    for (final raw in rawItems) {
      if (raw is! Map) continue;
      final item = Map<String, dynamic>.from(raw);
      final productMap = item['product'];
      if (productMap is! Map) continue;
      cartEntities.add(
        CartItemEntity(
          productEntity: ProductEntity.fromMap(
            Map<String, dynamic>.from(productMap),
          ),
          quantity: (item['quantity'] as num?)?.toInt() ?? 1,
          ripeness: RipenessChoice.parse(item['ripeness']),
          unit: ProductUnit.parse(item['unit']),
          unitPrice: parseOptionalNum(item['unitPrice']),
        ),
      );
    }

    return CartEntity(cartEntities);
  }

  Future<void> _saveCartToDatabase(CartEntity cartEntity) async {
    final List<Map<String, dynamic>> cartData =
        cartEntity.cartItems.map((cartItem) {
          return {
            'product': cartItem.productEntity.toModel().toJson(),
            'quantity': cartItem.quantity,
            'ripeness': cartItem.ripeness.storageValue,
            if (cartItem.unit != null)
              'unit': cartItem.unit!.storageValue,
            if (cartItem.unitPrice != null)
              'unitPrice': cartItem.unitPrice,
          };
        }).toList();

    try {
      final result = await databaseServices.getData(
        path: 'cart',
        documentID: getUser().uId,
      );

      if (result == null || (result is Map && result.isEmpty)) {
        await databaseServices.addData(
          path: 'cart',
          documentID: getUser().uId,
          data: {'cartItems': cartData},
        );
      } else {
        await databaseServices.updateData(
          path: 'cart',
          documentID: getUser().uId,
          data: {'cartItems': cartData},
        );
      }
    } catch (e) {
      print('Error updating cart data: $e');
    }
  }

  @override
  Future<void> updateCartItemQuantity(
    CartItemEntity updatedItem,
  ) async {
    final currentCart = await _getCartFromDatabase();
    final line = currentCart.getLine(updatedItem) ??
        currentCart.getCartItem(updatedItem.productEntity);
    if (line != null) {
      line.quantity = updatedItem.quantity;
      await _saveCartToDatabase(currentCart);
    }
  }

  @override
  Future<void> saveCart(CartEntity cartEntity) async {
    await _saveCartToDatabase(cartEntity);
  }

  @override
  Future<void> clearCart() async {
    await _saveCartToDatabase(CartEntity([]));
  }
}
