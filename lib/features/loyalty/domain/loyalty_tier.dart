import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:fakahani/features/checkout/domain/entities/checkout_rewards.dart';

/// Stage 3 pure logic: loyalty tiers, referral guards and
/// personal coupons. No Firebase/widget code, so every rule is
/// unit-tested.
///
/// Tier basis: LIFETIME earned points (`lifetimePointsEarned`
/// on the user doc, incremented in the same Firestore
/// transaction that earns points). Existing users predate that
/// field, so the basis falls back to max(lifetime, balance).
/// Redeeming points never demotes a tier.
///
/// Thresholds (1 point = 10 EGP of post-discount subtotal at
/// base rate): silver at 500 lifetime points (~5,000 EGP of
/// orders), gold at 1,500 (~15,000 EGP).
///
/// Perks are ONLY what the code actually applies:
/// - earn multiplier: base x1, silver x1.5, gold x2
///   (applied in [LoyaltyRules.pointsEarned] via OrderEntity).
/// - free-delivery threshold (no coupon): base/silver 1,500
///   EGP, gold 1,000 EGP (applied in PriceBreakdown via
///   OrderEntity). A coupon still cancels free delivery at
///   every tier, per the owner's delivery rule.
enum LoyaltyTier {
  base(threshold: 0, earnMultiplier: 1, freeDeliveryThreshold: 1500),
  silver(threshold: 500, earnMultiplier: 1.5, freeDeliveryThreshold: 1500),
  gold(threshold: 1500, earnMultiplier: 2, freeDeliveryThreshold: 1000);

  const LoyaltyTier({
    required this.threshold,
    required this.earnMultiplier,
    required this.freeDeliveryThreshold,
  });

  /// Lifetime earned points needed to reach this tier.
  final int threshold;
  final double earnMultiplier;
  final double freeDeliveryThreshold;

  String label({required bool isArabic}) => switch (this) {
    LoyaltyTier.base => isArabic ? 'عضو فاكهاني' : 'Fakahani member',
    LoyaltyTier.silver => isArabic ? 'فضي' : 'Silver',
    LoyaltyTier.gold => isArabic ? 'ذهبي' : 'Gold',
  };

  LoyaltyTier? get next => switch (this) {
    LoyaltyTier.base => LoyaltyTier.silver,
    LoyaltyTier.silver => LoyaltyTier.gold,
    LoyaltyTier.gold => null,
  };
}

abstract final class LoyaltyTiers {
  static int basis({required int balance, required int lifetimeEarned}) {
    final safeBalance = balance < 0 ? 0 : balance;
    final safeLifetime = lifetimeEarned < 0 ? 0 : lifetimeEarned;
    return safeLifetime > safeBalance ? safeLifetime : safeBalance;
  }

  static LoyaltyTier tierFor({
    required int balance,
    required int lifetimeEarned,
  }) {
    final points = basis(balance: balance, lifetimeEarned: lifetimeEarned);
    if (points >= LoyaltyTier.gold.threshold) return LoyaltyTier.gold;
    if (points >= LoyaltyTier.silver.threshold) return LoyaltyTier.silver;
    return LoyaltyTier.base;
  }

  /// Points still needed for the next tier; 0 at gold.
  static int pointsToNext({required int balance, required int lifetimeEarned}) {
    final tier = tierFor(balance: balance, lifetimeEarned: lifetimeEarned);
    final next = tier.next;
    if (next == null) return 0;
    final missing =
        next.threshold -
        basis(balance: balance, lifetimeEarned: lifetimeEarned);
    return missing < 0 ? 0 : missing;
  }

  /// 0..1 progress from the current tier threshold to the next.
  static double progress({required int balance, required int lifetimeEarned}) {
    final tier = tierFor(balance: balance, lifetimeEarned: lifetimeEarned);
    final next = tier.next;
    if (next == null) return 1;
    final span = next.threshold - tier.threshold;
    if (span <= 0) return 1;
    final done =
        basis(balance: balance, lifetimeEarned: lifetimeEarned) -
        tier.threshold;
    return (done / span).clamp(0, 1).toDouble();
  }
}

/// Balance + lifetime snapshot read from the user document.
class LoyaltyProfile {
  const LoyaltyProfile({this.balance = 0, this.lifetimeEarned = 0});

  factory LoyaltyProfile.fromUserData(Map<String, dynamic>? data) {
    int read(String key) {
      final value = (data?[key] as num?)?.toInt() ?? 0;
      return value < 0 ? 0 : value;
    }

    return LoyaltyProfile(
      balance: read('loyaltyPoints'),
      lifetimeEarned: read('lifetimePointsEarned'),
    );
  }

  final int balance;
  final int lifetimeEarned;

  LoyaltyTier get tier =>
      LoyaltyTiers.tierFor(balance: balance, lifetimeEarned: lifetimeEarned);
}

/// Referral rules. Reward: 50 points to the friend who redeems
/// and 50 points to the referrer (credited as a claimable
/// credit doc, because security rules rightly forbid writing
/// another user's balance). One redemption per account, never
/// your own code.
abstract final class ReferralRules {
  static const int rewardPoints = 50;
  static const String codePrefix = 'FAK-';

  /// Deterministic personal code from the uid, so it is stable
  /// across devices without a server. Unambiguous alphabet
  /// (no 0/O/1/I).
  static String codeForUser(String userId) {
    const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final digest = sha256.convert(utf8.encode('fakahani:$userId')).bytes;
    final body = List.generate(
      6,
      (i) => alphabet[digest[i] % alphabet.length],
    ).join();
    return '$codePrefix$body';
  }

  static String normalizeCode(String raw) {
    var code = raw.trim().toUpperCase().replaceAll(' ', '');
    if (code.isNotEmpty && !code.startsWith(codePrefix)) {
      code = '$codePrefix$code';
    }
    return code;
  }

  static bool isWellFormed(String code) =>
      RegExp(r'^FAK-[A-Z2-9]{6}$').hasMatch(normalizeCode(code));

  static String shareText({required String code, required bool isArabic}) =>
      isArabic
      ? 'جرّب فاكهاني، فاكهة طازة لحد بابك والدفع كاش عند الاستلام. '
            'استخدم كودي $code وهتكسب ${ReferralRules.rewardPoints} نقطة ولاء.'
      : 'Try Fakahani — fresh fruit to your door, cash on delivery. '
            'Use my code $code and earn ${ReferralRules.rewardPoints} loyalty '
            'points.';
}

enum ReferralStatus {
  success,
  invalidCode,
  notFound,
  selfReferral,
  alreadyRedeemed,
  failure,
}

/// Pure guard evaluation, mirrored by the Firestore
/// transaction (which re-checks against live documents).
ReferralStatus evaluateReferral({
  required String code,
  required String redeemerId,
  required String? referrerId,
  required bool redeemerAlreadyReferred,
}) {
  if (!ReferralRules.isWellFormed(code)) return ReferralStatus.invalidCode;
  if (referrerId == null || referrerId.isEmpty) {
    return ReferralStatus.notFound;
  }
  if (referrerId == redeemerId) return ReferralStatus.selfReferral;
  if (redeemerAlreadyReferred) return ReferralStatus.alreadyRedeemed;
  return ReferralStatus.success;
}

/// A coupon issued to one specific user
/// (`users/{uid}/coupons/{code}` or a global coupon carrying
/// `ownerId`). Reuses [Coupon] validation; adds ownership and
/// single-use state.
class PersonalCoupon {
  const PersonalCoupon({
    required this.coupon,
    required this.ownerId,
    this.used = false,
    this.titleAr,
    this.titleEn,
  });

  factory PersonalCoupon.fromJson(
    Map<String, dynamic> json, {
    String? documentId,
    String? fallbackOwnerId,
  }) {
    return PersonalCoupon(
      coupon: Coupon.fromJson(json, documentId: documentId),
      ownerId: json['ownerId']?.toString() ?? fallbackOwnerId ?? '',
      used: json['used'] == true,
      titleAr: json['titleAr']?.toString(),
      titleEn: json['titleEn']?.toString(),
    );
  }

  final Coupon coupon;
  final String ownerId;
  final bool used;
  final String? titleAr;
  final String? titleEn;

  String get code => coupon.code;

  String title({required bool isArabic}) {
    final localized = isArabic ? titleAr : titleEn;
    if (localized != null && localized.trim().isNotEmpty) return localized;
    final percent = coupon.percentOff;
    if (percent != null && percent > 0) {
      return isArabic
          ? 'خصم ${percent.toStringAsFixed(0)}٪'
          : '${percent.toStringAsFixed(0)}% off';
    }
    final fixed = coupon.fixedOff;
    if (fixed != null && fixed > 0) {
      return isArabic
          ? 'خصم ${fixed.toStringAsFixed(0)} جنيه'
          : '${fixed.toStringAsFixed(0)} EGP off';
    }
    return code;
  }

  /// Usable by [userId] right now (ownership + unused + the
  /// shared coupon rules).
  bool isUsableBy(String userId, {required double subtotal, DateTime? now}) {
    if (used) return false;
    if (ownerId.isNotEmpty && ownerId != userId) return false;
    return coupon.validate(subtotal: subtotal, now: now).isValid;
  }
}
