import 'package:fakahani/features/checkout/domain/entities/checkout_rewards.dart';
import 'package:fakahani/features/checkout/domain/entities/delivery_slot.dart';
import 'package:fakahani/features/checkout/domain/entities/delivery_zone.dart';
import 'package:fakahani/features/checkout/domain/entities/shipping_address_entity.dart';
import 'package:fakahani/features/home/domain/entities/cart_entity.dart';
import 'package:fakahani/features/loyalty/domain/loyalty_tier.dart';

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

  /// Applied coupon (additive): code + EGP discount, set only
  /// after the coupon validated against Firestore.
  String? couponCode;
  double couponDiscount = 0;

  /// Loyalty points redeemed on this order (1 point = 1 EGP).
  int pointsRedeemed = 0;

  /// Buyer's loyalty tier, loaded at checkout. Drives the
  /// earn multiplier and the gold free-delivery threshold.
  LoyaltyTier loyaltyTier = LoyaltyTier.base;

  /// Gift order (additive): recipient name is required when
  /// [isGift]; the message card is optional.
  bool isGift = false;
  String? giftRecipientName;
  String? giftMessage;

  /// Gift wrapping (Stage 4): on by default inside gift
  /// mode, can be switched off. The fee rate comes from the
  /// admin-stored `settings/store.giftWrappingFee` (honest
  /// default 0 = free wrapping) and is loaded at checkout.
  bool giftWrapping = true;
  double giftWrappingFeeRate = 0;

  /// Chosen delivery zone (Stage 4); null keeps the standard
  /// delivery rule exactly.
  DeliveryZone? deliveryZone;

  /// Wrapping fee actually charged on this order.
  double get giftWrappingFee =>
      isGift && giftWrapping ? giftWrappingFeeRate : 0;

  double get subtotal => cartEntity.subtotal;

  PriceBreakdown get breakdown => PriceBreakdown.compute(
    subtotal: subtotal,
    couponDiscount: couponDiscount,
    loyaltyDiscount: LoyaltyRules.discountFor(pointsRedeemed),
    freeDeliveryThreshold: loyaltyTier.freeDeliveryThreshold,
    zone: deliveryZone,
    giftWrappingFee: giftWrappingFee,
  );

  /// Points this order earns, on the subtotal left after
  /// coupon and redeemed-points discounts.
  int get pointsEarned => LoyaltyRules.pointsEarned(
    breakdown.subtotalAfterDiscounts,
    multiplier: loyaltyTier.earnMultiplier,
  );

  /// Cash on delivery is the only payment method. Without a
  /// zone, delivery is free at subtotal >= 1500 EGP unless a
  /// coupon is used; a chosen zone's own values govern.
  double calculateShippingCost() {
    return breakdown.deliveryFee;
  }

  double calcualteShippingDiscount() {
    return breakdown.couponDiscount + breakdown.loyaltyDiscount;
  }

  /// max(subtotal - coupon - loyalty, 0) + delivery fee
  /// + gift-wrapping fee.
  double calculateTotalPriceAfterDiscountAndShipping() {
    return breakdown.total;
  }

  @override
  String toString() {
    return 'OrderEntity{userID: $userID, cartEntity: $cartEntity, '
        'payWithCash: $payWithCash, '
        'shippingAddressEntity: $shippingAddressEntity}';
  }
}
