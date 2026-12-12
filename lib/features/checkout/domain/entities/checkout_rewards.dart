import 'dart:math' as math;

import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/features/checkout/data/model/order_product_model.dart';
import 'package:fakahani/features/home/domain/entities/cart_entity.dart';
import 'package:fakahani/features/checkout/domain/entities/delivery_zone.dart';
import 'package:fakahani/features/home/domain/entities/cart_item_entity.dart';

/// Phase 4 PR2 pure logic: coupons, loyalty points, gift
/// validation, the discounted price breakdown and reorder
/// merging. No Firebase or widget code lives here, so every
/// rule is unit-testable. Coupons themselves are read from the
/// Firestore `coupons` collection; none are hardcoded.

enum CouponStatus {
  valid,
  notFound,
  inactive,
  expired,
  belowMinimum,
  invalidDefinition,
}

class Coupon {
  const Coupon({
    required this.code,
    this.percentOff,
    this.fixedOff,
    this.minSubtotal = 0,
    this.maxDiscount,
    this.expiresAt,
    this.active = true,
  });

  /// Parses a Firestore coupon document. Expected fields:
  /// `code` (string), `percentOff` or `fixedOff` (number),
  /// optional `minSubtotal`, `maxDiscount`, `expiresAt`
  /// (ISO-8601 string) and `active` (bool, default true).
  /// The document id may be the code itself.
  factory Coupon.fromJson(Map<String, dynamic> json, {String? documentId}) {
    double? numOrNull(Object? v) => (v as num?)?.toDouble();
    return Coupon(
      code: normalizeCode(json['code']?.toString() ?? documentId ?? ''),
      percentOff: numOrNull(json['percentOff']),
      fixedOff: numOrNull(json['fixedOff']),
      minSubtotal: numOrNull(json['minSubtotal']) ?? 0,
      maxDiscount: numOrNull(json['maxDiscount']),
      expiresAt: DateTime.tryParse(json['expiresAt']?.toString() ?? ''),
      active: json['active'] != false,
    );
  }

  final String code;

  /// Percentage discount (e.g. 10 means 10% off the subtotal).
  final double? percentOff;

  /// Fixed EGP amount off the subtotal.
  final double? fixedOff;
  final double minSubtotal;

  /// Optional cap for percentage coupons.
  final double? maxDiscount;
  final DateTime? expiresAt;
  final bool active;

  static String normalizeCode(String raw) => raw.trim().toUpperCase();

  CouponResult validate({required double subtotal, DateTime? now}) {
    if (!active) return const CouponResult(CouponStatus.inactive);
    final expiry = expiresAt;
    if (expiry != null && !(now ?? DateTime.now()).isBefore(expiry)) {
      return const CouponResult(CouponStatus.expired);
    }
    if (subtotal < minSubtotal) {
      return const CouponResult(CouponStatus.belowMinimum);
    }
    final percent = percentOff;
    final fixed = fixedOff;
    double discount;
    if (percent != null && percent > 0) {
      discount = subtotal * percent / 100;
      final cap = maxDiscount;
      if (cap != null && cap >= 0) {
        discount = math.min(discount, cap);
      }
    } else if (fixed != null && fixed > 0) {
      discount = fixed;
    } else {
      return const CouponResult(CouponStatus.invalidDefinition);
    }
    discount = math.min(discount, math.max(subtotal, 0));
    return CouponResult(CouponStatus.valid, discount: _round2(discount));
  }
}

class CouponResult {
  const CouponResult(this.status, {this.discount = 0});

  final CouponStatus status;
  final double discount;

  bool get isValid => status == CouponStatus.valid;
}

/// Loyalty rules, named so they can be tuned in one place.
abstract final class LoyaltyRules {
  /// Earn 1 point per full 10 EGP of the subtotal that
  /// remains after coupon and redeemed-points discounts.
  static const double egpPerEarnedPoint = 10;

  /// One redeemed point is worth 1 EGP.
  static const double egpPerRedeemedPoint = 1;

  /// Smallest redemption allowed in one order.
  static const int minRedeemPoints = 50;

  /// Redeemed points may cover at most this share of the
  /// subtotal after the coupon discount.
  static const double maxRedeemShare = 0.20;

  /// [multiplier] is the loyalty-tier earn multiplier
  /// (base x1, silver x1.5, gold x2); floored to whole points.
  static int pointsEarned(
    double subtotalAfterDiscounts, {
    double multiplier = 1,
  }) {
    if (subtotalAfterDiscounts <= 0 || multiplier <= 0) return 0;
    return (subtotalAfterDiscounts / egpPerEarnedPoint * multiplier).floor();
  }

  /// Points that may actually be redeemed now: capped by the
  /// balance, by [maxRedeemShare] and by the amount payable;
  /// 0 when below [minRedeemPoints].
  static int redeemablePoints({
    required int balance,
    required double subtotalAfterCoupon,
  }) {
    if (balance <= 0 || subtotalAfterCoupon <= 0) return 0;
    final shareCap =
        (subtotalAfterCoupon * maxRedeemShare / egpPerRedeemedPoint).floor();
    final payableCap = (subtotalAfterCoupon / egpPerRedeemedPoint).floor();
    final allowed = math.min(balance, math.min(shareCap, payableCap));
    return allowed >= minRedeemPoints ? allowed : 0;
  }

  static double discountFor(int points) =>
      points <= 0 ? 0 : points * egpPerRedeemedPoint;

  /// Balance after one order's earn/redeem, or null when the
  /// redemption cannot be covered by [balance] (double-spend
  /// guard) or any input is negative. This is the exact math
  /// the Firestore transaction applies, kept pure so it is
  /// unit-tested without Firebase.
  static int? balanceAfter({
    required int balance,
    required int earned,
    required int redeemed,
  }) {
    if (balance < 0 || earned < 0 || redeemed < 0) return null;
    if (redeemed > balance) return null;
    return balance - redeemed + earned;
  }
}

/// The one discounted breakdown:
/// total = max(subtotal - coupon - loyalty, 0)
///       + delivery fee + gift-wrapping fee.
/// An empty cart totals 0 (no fee on nothing). Delivery fee:
/// a chosen [DeliveryZone] governs with its own fee/free
/// threshold; no zone keeps the standard rule exactly (60,
/// free at >= 1500 or the loyalty threshold, coupon cancels
/// free delivery in both cases).
class PriceBreakdown {
  const PriceBreakdown({
    required this.subtotal,
    required this.couponDiscount,
    required this.loyaltyDiscount,
    required this.deliveryFee,
    required this.total,
    this.giftWrappingFee = 0,
  });

  factory PriceBreakdown.compute({
    required double subtotal,
    double couponDiscount = 0,
    double loyaltyDiscount = 0,
    double? deliveryFee,
    double? freeDeliveryThreshold,
    DeliveryZone? zone,
    double giftWrappingFee = 0,
  }) {
    final fee =
        deliveryFee ??
        deliveryFeeWithZone(
          subtotal: subtotal,
          hasCoupon: couponDiscount > 0,
          zone: zone,
          freeThreshold: freeDeliveryThreshold,
        );
    final coupon = _round2(
      math.min(math.max(couponDiscount, 0), math.max(subtotal, 0)),
    );
    final loyalty = _round2(
      math.min(math.max(loyaltyDiscount, 0), math.max(subtotal - coupon, 0)),
    );
    final wrapping = subtotal <= 0
        ? 0.0
        : _round2(math.max(giftWrappingFee, 0));
    final payable = math.max(subtotal - coupon - loyalty, 0.0);
    return PriceBreakdown(
      subtotal: subtotal,
      couponDiscount: coupon,
      loyaltyDiscount: loyalty,
      deliveryFee: subtotal <= 0 ? 0 : fee,
      giftWrappingFee: wrapping,
      total: subtotal <= 0 ? 0 : _round2(payable + fee + wrapping),
    );
  }

  final double subtotal;
  final double couponDiscount;
  final double loyaltyDiscount;
  final double deliveryFee;

  /// Gift-wrapping fee actually charged (0 when wrapping is
  /// off or the admin-set fee is 0).
  final double giftWrappingFee;
  final double total;

  double get subtotalAfterDiscounts =>
      math.max(subtotal - couponDiscount - loyaltyDiscount, 0);
}

enum GiftStatus { valid, recipientRequired }

/// A gift order needs a recipient name; the message card is
/// optional. Non-gift orders are always valid here.
GiftStatus validateGift({required bool isGift, String? recipientName}) {
  if (!isGift) return GiftStatus.valid;
  if ((recipientName ?? '').trim().isEmpty) {
    return GiftStatus.recipientRequired;
  }
  return GiftStatus.valid;
}

class ReorderResult {
  const ReorderResult({
    required this.cart,
    required this.addedItems,
    required this.addedQuantity,
    required this.skippedItems,
  });

  final CartEntity cart;

  /// Distinct order lines merged into the cart.
  final int addedItems;
  final int addedQuantity;

  /// Order lines skipped (no product code or bad quantity);
  /// reported to the user, never silently dropped.
  final int skippedItems;
}

/// Merges a past order's snapshot lines into [current],
/// adding quantities for products already in the cart
/// (matched by product code). Snapshot name/price/image are
/// kept for newly added lines, exactly as ordered before.
ReorderResult mergeReorder({
  required CartEntity current,
  required List<OrderProductModel> orderProducts,
}) {
  final items = current.cartItems
      .map((item) => item.copyWithQuantity(item.quantity))
      .toList();
  var addedItems = 0;
  var addedQuantity = 0;
  var skipped = 0;
  for (final product in orderProducts) {
    if (product.code.trim().isEmpty || product.quantity <= 0) {
      skipped++;
      continue;
    }
    final index = items.indexWhere(
      (item) =>
          item.productEntity.code == product.code &&
          item.ripeness == product.ripeness &&
          (product.unit == null || item.effectiveUnit == product.unit),
    );
    if (index >= 0) {
      items[index].quantity += product.quantity;
    } else {
      items.add(
        CartItemEntity(
          ripeness: product.ripeness,
          unit: product.unit,
          unitPrice: product.price,
          productEntity: ProductEntity(
            name: product.name,
            nameAr: product.nameAr,
            nameEn: product.nameEn,
            id: product.code,
            code: product.code,
            description: '',
            price: product.price,
            isFeaturedItem: false,
            imageURL: product.imageUrl.isEmpty ? null : product.imageUrl,
            expiryMonth: 0,
            numberOfCalories: 0,
            uintAmount: 1,
            reviews: const [],
          ),
          quantity: product.quantity,
        ),
      );
    }
    addedItems++;
    addedQuantity += product.quantity;
  }
  return ReorderResult(
    cart: CartEntity(items),
    addedItems: addedItems,
    addedQuantity: addedQuantity,
    skippedItems: skipped,
  );
}

double _round2(double value) => double.parse(value.toStringAsFixed(2));

class BuyAgainResult {
  const BuyAgainResult({
    required this.cart,
    required this.addedItems,
    required this.addedQuantity,
    required this.unavailableNames,
    required this.cappedNames,
  });

  final CartEntity cart;
  final int addedItems;
  final int addedQuantity;

  /// Lines not added because the product is gone, inactive
  /// or out of stock — reported by name, never silently
  /// dropped.
  final List<String> unavailableNames;

  /// Lines added with less than the ordered quantity
  /// because live stock capped them.
  final List<String> cappedNames;
}

/// Buy-again against the LIVE catalogue: quantities are
/// stock-capped, unavailable products are skipped and
/// reported, and lines carry the live product (current
/// price/image), not the stale order snapshot.
BuyAgainResult mergeBuyAgain({
  required CartEntity current,
  required List<OrderProductModel> orderProducts,
  required List<ProductEntity> catalog,
  required bool isArabic,
}) {
  final byCode = {for (final p in catalog) p.code: p};
  final items = current.cartItems
      .map((item) => item.copyWithQuantity(item.quantity))
      .toList();
  final cart = CartEntity(items);
  var addedItems = 0;
  var addedQuantity = 0;
  final unavailable = <String>[];
  final capped = <String>[];
  for (final line in orderProducts) {
    final name = line.nameFor(isArabic: isArabic);
    final product = byCode[line.code];
    if (line.code.trim().isEmpty ||
        line.quantity <= 0 ||
        product == null ||
        !product.isActive ||
        product.stock == 0) {
      unavailable.add(name);
      continue;
    }
    final added = cart.addCartItem(
      CartItemEntity(
        productEntity: product,
        quantity: line.quantity,
        ripeness: line.ripeness,
        unit: line.unit,
      ),
    );
    if (added <= 0) {
      unavailable.add(name);
      continue;
    }
    addedItems++;
    addedQuantity += added;
    if (added < line.quantity) capped.add(name);
  }
  return BuyAgainResult(
    cart: cart,
    addedItems: addedItems,
    addedQuantity: addedQuantity,
    unavailableNames: unavailable,
    cappedNames: capped,
  );
}
