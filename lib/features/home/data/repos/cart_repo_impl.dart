import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/helpers/functions/get_user.dart';
import 'package:fakahani/core/networking/firebase/database_service.dart';
import 'package:fakahani/features/home/domain/entities/cart_entity.dart';
import 'package:fakahani/features/home/domain/entities/cart_item_entity.dart';
import 'package:fakahani/features/home/domain/repos/cart_repo.dart';

class CartRepoImpl implements CartRepo {
  CartRepoImpl({required this.databaseServices});
  final DatabaseServices databaseServices;

  @override
  Future<void> addProductToCart(ProductEntity productEntity) async {
    final CartEntity currentCart = await _getCartFromDatabase();
    final bool isProductExist = currentCart.isExist(productEntity);

    if (isProductExist) {
      final cartItem = currentCart.getCartItem(productEntity);
      cartItem?.increaseQuantity();
    } else {
      final cartItem = CartItemEntity(
        productEntity: productEntity,
      );
      currentCart.addCartItem(cartItem);
    }

    // Save the cart to the database
    await _saveCartToDatabase(currentCart);
  }

  @override
  Future<void> removeProductFromCart(CartItemEntity cartItemEntity) async {
    final CartEntity currentCart = await _getCartFromDatabase();
    currentCart.removeCartItem(cartItemEntity);
    await _saveCartToDatabase(currentCart);
  }

  @override
  Future<CartEntity> getCart() async {
    return _getCartFromDatabase();
  }

  // Fetch the cart from the database
Future<CartEntity> _getCartFromDatabase() async {
  final result = await databaseServices.getData(
    path: 'cart',
    documentID: getUser().uId,
  );

  if (result == null || result is! Map || result['cartItems'] == null) {
    return CartEntity([]);
  }

  final cartItems = List<Map<String, dynamic>>.from(result['cartItems']);

  final cartEntities = cartItems.map<CartItemEntity>((item) {
    final productMap = item['product'] ?? {};
    final product = ProductEntity.fromMap(productMap); // يحتوي على reviews من قاعدة البيانات الأصلية فقط
    return CartItemEntity(
      productEntity: product,
      quantity: item['quantity'] ?? 1,
    );
  }).toList();

  return CartEntity(cartEntities);
}


Future<void> _saveCartToDatabase(CartEntity cartEntity) async {
  final List<Map<String, dynamic>> cartData =
      cartEntity.cartItems.map((cartItem) {
        final product = cartItem.productEntity.toModel().toJson();

        return {
          'product': product, // بدون reviews
          'quantity': cartItem.quantity,
        };
      }).toList();

  try {
    final result = await databaseServices.getData(
      path: 'cart',
      documentID: getUser().uId,
    );

    if (result == null || result.isEmpty) {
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
Future<void> updateCartItemQuantity(CartItemEntity updatedItem) async {
  final currentCart = await _getCartFromDatabase();

  final index = currentCart.cartItems.indexWhere(
    (item) => item.productEntity == updatedItem.productEntity,
  );

  if (index != -1) {
    currentCart.cartItems[index].quantity = updatedItem.quantity;
    await _saveCartToDatabase(currentCart);
  }
}


  @override
  Future<void> saveCart(CartEntity cartEntity) async {
    await _saveCartToDatabase(cartEntity);
  }

  @override
  Future<void> clearCart() async {
    final CartEntity currentCart = CartEntity([]); // Empty cart
    await _saveCartToDatabase(currentCart); // Save the empty cart
  }
}
