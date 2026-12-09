import 'package:fakahani/features/checkout/domain/entities/shipping_address_entity.dart';
import 'package:fakahani/features/home/domain/entities/cart_entity.dart';

class OrderEntity {
  OrderEntity(this.cartEntity, {this.payWithCash = true, required this.userID,required this.shippingAddressEntity});

  final CartEntity cartEntity;
  bool? payWithCash;
  ShippingAddressEntity shippingAddressEntity;
  final String userID;

  /// Cash on delivery is the only payment method; the delivery fee
  /// shown in the shipping step is always charged.
  double calculateShippingCost() {
    return 60;
  }

  double calcualteShippingDiscount() {
    return 0;
  }

  double calculateTotalPriceAfterDiscountAndShipping() {
    return cartEntity.calculateTotalPrice() +
        calculateShippingCost() -
        calcualteShippingDiscount();
  }

  @override
  String toString() {
    return 'OrderEntity{userID: $userID, cartEntity: $cartEntity, payWithCash: $payWithCash, shippingAddressEntity: $shippingAddressEntity}';
  }
}
