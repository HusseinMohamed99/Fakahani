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
      cartItem.increaseQuantity();
    } else {
      final cartItem = CartItemEntity(
        productEntity: productEntity,
        quantity: 1,
      );
      currentCart.addCartItem(cartItem);
    }

    // حفظ السلة إلى قاعدة البيانات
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

  // جلب السلة من قاعدة البيانات
  Future<CartEntity> _getCartFromDatabase() async {
    final result = await databaseServices.getData(path: 'cart');
    if (result == null || result is! List || result.isEmpty) {
      return CartEntity([]); // العودة بسلة فارغة إذا كانت البيانات غير موجودة
    }

    final List<Map<String, dynamic>> cartItems =
        List<Map<String, dynamic>>.from(result);

    // تحويل العناصر إلى CartItemEntity
    final cartEntities =
        cartItems.map<CartItemEntity>((item) {
          final product = ProductEntity.fromMap(
            item['product'],
          ); // تحويل المنتج من Map إلى ProductEntity
          return CartItemEntity(
            productEntity: product,
            quantity: item['quantity'],
          );
        }).toList();

    return CartEntity(cartEntities);
  }

  Future<void> _saveCartToDatabase(CartEntity cartEntity) async {
     List<Map<String, dynamic>> cartData =
        cartEntity.cartItems.map((cartItem) {
          final productData =
              cartItem.productEntity.toModel(); // تحويل المنتج إلى نموذج
          final reviews =
              productData.reviews.map((review) => review.toJson()).toList();

          return {
            'product': cartItem.productEntity.toModel().toJson(),
            'quantity': cartItem.quantity,
            'reviews': reviews,
          };
        }).toList();

    // التأكد من وجود المستند أولاً
    try {
      final documentRef = databaseServices.getData(path: 'cart');
      final snapshot = await documentRef;

      if (snapshot.exists) {
        // إذا كان المستند موجودًا، استخدم updateData
        await databaseServices.updateData(
          path: 'cart',
          documentID: getUser().uId,
          data: {'cartItems': cartData},
        );
      } else {
        // إذا لم يكن موجودًا، استخدم setData لإنشاء المستند
        await databaseServices.addData(
          path: 'cart',
          documentID: getUser().uId,
          data: {'cartItems': cartData},
        );
      }
    } catch (e) {
      print('Error updating data: $e');
    }
  }

  @override
  Future<void> clearCart() async {
    final CartEntity currentCart = CartEntity([]); // سلة فارغة
    await _saveCartToDatabase(currentCart); // حفظ السلة الفارغة
  }
}
