import 'package:fakahani/features/checkout/domain/entities/checkout_rewards.dart';
import 'package:fakahani/features/home/domain/entities/cart_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('delivery fee rule', () {
    test('subtotal below 1500 pays 60', () {
      expect(CartEntity.deliveryFeeFor(subtotal: 1499.99), 60);
      final breakdown = PriceBreakdown.compute(subtotal: 1000);
      expect(breakdown.deliveryFee, 60);
      expect(breakdown.total, 1060);
    });

    test('subtotal at or above 1500 without coupon is free', () {
      expect(CartEntity.deliveryFeeFor(subtotal: 1500), 0);
      expect(CartEntity.deliveryFeeFor(subtotal: 2000), 0);
      final breakdown = PriceBreakdown.compute(subtotal: 1500);
      expect(breakdown.deliveryFee, 0);
      expect(breakdown.total, 1500);
    });

    test('subtotal at or above 1500 with coupon pays 60', () {
      expect(CartEntity.deliveryFeeFor(subtotal: 1500, hasCoupon: true), 60);
      final breakdown = PriceBreakdown.compute(
        subtotal: 2000,
        couponDiscount: 100,
      );
      expect(breakdown.deliveryFee, 60);
      expect(breakdown.total, 1960);
    });
  });
}
