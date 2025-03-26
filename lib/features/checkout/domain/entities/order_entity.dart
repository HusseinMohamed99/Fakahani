import 'package:fakahani/features/checkout/domain/entities/shipping_address_entity.dart';
import 'package:fakahani/features/home/domain/entities/cart_entity.dart';

class OrderEntity {
  OrderEntity(this.cartEntity, {this.payWithCash, required this.userID,required this.shippingAddressEntity});

  final CartEntity cartEntity;
  bool? payWithCash;
  ShippingAddressEntity shippingAddressEntity;
  final String userID;

  double calculateShippingCost() {
    if (payWithCash ?? false) {
      return 0;
    } else {
      return 60;
    }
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
