import 'package:fakahani/features/checkout/domain/entities/delivery_slot.dart';
import 'package:fakahani/features/checkout/domain/entities/shipping_address_entity.dart';
import 'package:fakahani/features/home/domain/entities/cart_entity.dart';

class OrderEntity {
  OrderEntity(
    this.cartEntity, {
    this.payWithCash = true,
    required this.userID,
    required this.shippingAddressEntity,
    this.deliverySlot,
  });

  final CartEntity cartEntity;
  bool? payWithCash;
  ShippingAddressEntity shippingAddressEntity;
  final String userID;

  /// Chosen delivery window; persisted locally and carried on
  /// the order as an additive optional field.
  DeliverySlot? deliverySlot;

  /// Cash on delivery is the only payment method; the delivery fee
  /// shown in the shipping step is always charged.
  double calculateShippingCost() {
    return CartEntity.deliveryFee;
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
