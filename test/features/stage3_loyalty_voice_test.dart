import 'package:fakahani/features/checkout/domain/entities/checkout_rewards.dart';
import 'package:fakahani/features/home/domain/entities/cart_entity.dart';
import 'package:fakahani/features/loyalty/domain/loyalty_tier.dart';
import 'package:fakahani/features/search/data/voice_search_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('loyalty tiers', () {
    test('thresholds from lifetime earned', () {
      expect(
        LoyaltyTiers.tierFor(balance: 0, lifetimeEarned: 499),
        LoyaltyTier.base,
      );
      expect(
        LoyaltyTiers.tierFor(balance: 0, lifetimeEarned: 500),
        LoyaltyTier.silver,
      );
      expect(
        LoyaltyTiers.tierFor(balance: 0, lifetimeEarned: 1500),
        LoyaltyTier.gold,
      );
    });

    test('redeeming never demotes; balance is legacy fallback', () {
      // Earned 1600 lifetime, redeemed down to 10: still gold.
      expect(
        LoyaltyTiers.tierFor(balance: 10, lifetimeEarned: 1600),
        LoyaltyTier.gold,
      );
      // Pre-lifetime-field user: balance alone counts.
      expect(
        LoyaltyTiers.tierFor(balance: 600, lifetimeEarned: 0),
        LoyaltyTier.silver,
      );
      expect(
        LoyaltyTiers.tierFor(balance: -5, lifetimeEarned: -1),
        LoyaltyTier.base,
      );
    });

    test('progress and points to next', () {
      expect(LoyaltyTiers.pointsToNext(balance: 0, lifetimeEarned: 400), 100);
      expect(LoyaltyTiers.pointsToNext(balance: 0, lifetimeEarned: 2000), 0);
      expect(
        LoyaltyTiers.progress(balance: 0, lifetimeEarned: 1000),
        closeTo(0.5, 0.001),
      );
      expect(LoyaltyTiers.progress(balance: 0, lifetimeEarned: 9999), 1);
    });

    test('profile parsing is tolerant', () {
      final profile = LoyaltyProfile.fromUserData({
        'loyaltyPoints': 120,
        'lifetimePointsEarned': 1700,
      });
      expect(profile.balance, 120);
      expect(profile.tier, LoyaltyTier.gold);
      expect(const LoyaltyProfile().tier, LoyaltyTier.base);
    });
  });

  group('tier perks are real in checkout math', () {
    test('earn multiplier applies and floors', () {
      expect(LoyaltyRules.pointsEarned(1000), 100);
      expect(LoyaltyRules.pointsEarned(1000, multiplier: 1.5), 150);
      expect(LoyaltyRules.pointsEarned(1000, multiplier: 2), 200);
      expect(LoyaltyRules.pointsEarned(95, multiplier: 1.5), 14);
      expect(LoyaltyRules.pointsEarned(0, multiplier: 2), 0);
    });

    test('gold free delivery from 1000, coupon still cancels', () {
      expect(CartEntity.deliveryFeeFor(subtotal: 1000, freeThreshold: 1000), 0);
      expect(
        CartEntity.deliveryFeeFor(
          subtotal: 1000,
          hasCoupon: true,
          freeThreshold: 1000,
        ),
        CartEntity.deliveryFee,
      );
      expect(CartEntity.deliveryFeeFor(subtotal: 1000), CartEntity.deliveryFee);
      final breakdown = PriceBreakdown.compute(
        subtotal: 1200,
        freeDeliveryThreshold: LoyaltyTier.gold.freeDeliveryThreshold,
      );
      expect(breakdown.deliveryFee, 0);
      expect(breakdown.total, 1200);
    });
  });

  group('referral', () {
    test('code is deterministic, well-formed, user-specific', () {
      final a = ReferralRules.codeForUser('user-a');
      expect(a, ReferralRules.codeForUser('user-a'));
      expect(a, isNot(ReferralRules.codeForUser('user-b')));
      expect(ReferralRules.isWellFormed(a), isTrue);
      expect(ReferralRules.normalizeCode(' abc234 '), 'FAK-ABC234');
      expect(ReferralRules.isWellFormed('FAK-IO01'), isFalse);
      expect(ReferralRules.isWellFormed(''), isFalse);
    });

    test('guards: self, already, unknown, invalid', () {
      final code = ReferralRules.codeForUser('friend');
      expect(
        evaluateReferral(
          code: code,
          redeemerId: 'me',
          referrerId: 'friend',
          redeemerAlreadyReferred: false,
        ),
        ReferralStatus.success,
      );
      expect(
        evaluateReferral(
          code: code,
          redeemerId: 'friend',
          referrerId: 'friend',
          redeemerAlreadyReferred: false,
        ),
        ReferralStatus.selfReferral,
      );
      expect(
        evaluateReferral(
          code: code,
          redeemerId: 'me',
          referrerId: 'friend',
          redeemerAlreadyReferred: true,
        ),
        ReferralStatus.alreadyRedeemed,
      );
      expect(
        evaluateReferral(
          code: code,
          redeemerId: 'me',
          referrerId: null,
          redeemerAlreadyReferred: false,
        ),
        ReferralStatus.notFound,
      );
      expect(
        evaluateReferral(
          code: 'junk!',
          redeemerId: 'me',
          referrerId: 'friend',
          redeemerAlreadyReferred: false,
        ),
        ReferralStatus.invalidCode,
      );
    });

    test('share text carries code and real reward, ar/en', () {
      final code = ReferralRules.codeForUser('me');
      expect(
        ReferralRules.shareText(code: code, isArabic: true),
        contains(code),
      );
      expect(
        ReferralRules.shareText(code: code, isArabic: false),
        contains('${ReferralRules.rewardPoints}'),
      );
    });
  });

  group('personal coupons', () {
    PersonalCoupon coupon({
      String owner = 'me',
      bool used = false,
      Map<String, dynamic> extra = const {},
    }) => PersonalCoupon.fromJson({
      'code': 'VIP10',
      'percentOff': 10,
      'ownerId': owner,
      'used': used,
      ...extra,
    });

    test('owner can use, others cannot, used cannot', () {
      expect(coupon().isUsableBy('me', subtotal: 500), isTrue);
      expect(coupon().isUsableBy('someone-else', subtotal: 500), isFalse);
      expect(coupon(used: true).isUsableBy('me', subtotal: 500), isFalse);
    });

    test('shared coupon rules still apply (expiry/minimum)', () {
      final expired = coupon(extra: {'expiresAt': '2020-01-01T00:00:00Z'});
      expect(expired.isUsableBy('me', subtotal: 500), isFalse);
      final min = coupon(extra: {'minSubtotal': 1000});
      expect(min.isUsableBy('me', subtotal: 500), isFalse);
      expect(min.isUsableBy('me', subtotal: 1500), isTrue);
    });

    test('title falls back to real discount, localized first', () {
      expect(coupon().title(isArabic: false), '10% off');
      expect(coupon().title(isArabic: true), contains('10'));
      final titled = coupon(extra: {'titleAr': 'هدية', 'titleEn': 'Gift'});
      expect(titled.title(isArabic: true), 'هدية');
      expect(titled.title(isArabic: false), 'Gift');
    });
  });

  group('voice search locale', () {
    test('ar_EG preferred, then any Arabic, else device default', () {
      expect(
        VoiceSearchService.pickArabicLocale(['en_US', 'ar_SA', 'ar_EG']),
        'ar_EG',
      );
      expect(VoiceSearchService.pickArabicLocale(['en_US', 'ar-SA']), 'ar-SA');
      expect(VoiceSearchService.pickArabicLocale(['en_US', 'fr_FR']), isNull);
      expect(VoiceSearchService.pickArabicLocale(const []), isNull);
    });
  });
}
