
import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/features/home/domain/entities/cart_item_entity.dart';

class CartEntity {
  CartEntity(this.cartItems);
  final List<CartItemEntity> cartItems;

  // إضافة عنصر جديد إلى السلة
  void addCartItem(CartItemEntity cartItemEntity) {
    // التحقق إذا كان العنصر موجودًا بالفعل في السلة
    if (!isExist(cartItemEntity.productEntity)) {
      cartItems.add(cartItemEntity);
    } else {
      // إذا كان العنصر موجودًا، نقوم بزيادة الكمية فقط
      getCartItem(cartItemEntity.productEntity).increaseQuantity();
    }
  }

  // إزالة عنصر من السلة
  void removeCartItem(CartItemEntity cartItemEntity) {
    cartItems.remove(cartItemEntity);
  }

  // التحقق إذا كان العنصر موجودًا في السلة
  bool isExist(ProductEntity product) {
    return cartItems.any((cartItem) => cartItem.productEntity == product);
  }

  // الحصول على عنصر من السلة بناءً على المنتج
  CartItemEntity getCartItem(ProductEntity product) {
    return cartItems.firstWhere(
      (cartItem) => cartItem.productEntity == product,
      orElse: () => CartItemEntity(productEntity: product, quantity: 1), // إرجاع عنصر افتراضي إذا لم يكن موجودًا
    );
  }

  // حساب إجمالي السعر
  double calculateTotalPrice() {
    double totalPrice = 0;
    for (var cartItem in cartItems) {
      totalPrice += cartItem.calculateTotalPrice();
    }

    // تنسيق السعر الإجمالي إلى منزلتين عشريتين
    totalPrice = double.parse(totalPrice.toStringAsFixed(2));

    return totalPrice % 1 == 0 ? totalPrice.toInt().toDouble() : totalPrice;
  }

  // مسح السلة
  void clear() {
    cartItems.clear();
  }
}
