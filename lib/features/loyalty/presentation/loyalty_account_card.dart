import 'dart:async';

import 'package:fakahani/core/di/dependency_injection.dart';
import 'package:fakahani/core/helpers/extensions/snack_bar_extension.dart';
import 'package:fakahani/core/repos/orders_repo/orders_repo.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/theming/app_text_styles.dart';
import 'package:fakahani/core/widgets/app_text_field.dart';
import 'package:fakahani/core/widgets/fakahani_icons.dart';
import 'package:fakahani/features/loyalty/domain/loyalty_tier.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// My Account loyalty card (Stage 3): tier badge + progress,
/// real perks only (earn multiplier, gold free-delivery
/// threshold), personal coupons, and referral code
/// share/redeem. Claims pending referral credits on load.
class LoyaltyAccountCard extends StatefulWidget {
  const LoyaltyAccountCard({super.key, required this.userId});

  final String userId;

  @override
  State<LoyaltyAccountCard> createState() => _LoyaltyAccountCardState();
}

class _LoyaltyAccountCardState extends State<LoyaltyAccountCard> {
  final _referralController = TextEditingController();
  LoyaltyProfile? _profile;
  List<PersonalCoupon> _coupons = const [];
  String? _myCode;
  bool _redeeming = false;

  OrdersRepo get _repo => getIt<OrdersRepo>();

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _referralController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final claimed = await _repo.claimReferralCredits(widget.userId);
    final results = await Future.wait([
      _repo.getLoyaltyProfile(widget.userId),
      _repo.getPersonalCoupons(widget.userId),
      _repo.ensureReferralCode(widget.userId),
    ]);
    if (!mounted) return;
    setState(() {
      _profile = results[0] as LoyaltyProfile;
      _coupons = results[1] as List<PersonalCoupon>;
      _myCode = results[2] as String;
    });
    if (claimed > 0) {
      final isArabic = Localizations.localeOf(context).languageCode == 'ar';
      context.showSuccessSnackBar(
        isArabic
            ? 'وصلتك $claimed نقطة من دعوات أصحابك'
            : 'You received $claimed points from friend referrals',
      );
    }
  }

  Future<void> _redeem() async {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    setState(() => _redeeming = true);
    final status = await _repo.redeemReferral(
      userId: widget.userId,
      code: _referralController.text,
    );
    if (!mounted) return;
    setState(() => _redeeming = false);
    switch (status) {
      case ReferralStatus.success:
        _referralController.clear();
        context.showSuccessSnackBar(
          isArabic
              ? 'مبروك! كسبت ${ReferralRules.rewardPoints} نقطة'
              : 'You earned ${ReferralRules.rewardPoints} points',
        );
        unawaited(_load());
      case ReferralStatus.selfReferral:
        context.showErrorSnackBar(
          isArabic ? 'ده كودك انت، ابعته لصاحبك' : 'That is your own code',
        );
      case ReferralStatus.alreadyRedeemed:
        context.showErrorSnackBar(
          isArabic
              ? 'استخدمت كود دعوة قبل كده'
              : 'You already redeemed a referral code',
        );
      case ReferralStatus.invalidCode || ReferralStatus.notFound:
        context.showErrorSnackBar(
          isArabic ? 'الكود مش صحيح' : 'That code is not valid',
        );
      case ReferralStatus.failure:
        context.showErrorSnackBar(
          isArabic ? 'حصلت مشكلة، جرّب تاني' : 'Something failed, try again',
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final profile = _profile;
    if (profile == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    final tier = profile.tier;
    final toNext = LoyaltyTiers.pointsToNext(
      balance: profile.balance,
      lifetimeEarned: profile.lifetimeEarned,
    );
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: colors.accent,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: FakahaniIcon(
                  FakahaniIconKind.loyalty,
                  color: colors.onAccent,
                ),
              ),
              Gaps.w12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isArabic
                          ? 'نقاطي: ${profile.balance}'
                          : 'My points: ${profile.balance}',
                      style: context.textStyles.titleMedium,
                    ),
                    Text(
                      tier.label(isArabic: isArabic),
                      style: context.textStyles.bodyMedium.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Gaps.h12,
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            child: LinearProgressIndicator(
              value: LoyaltyTiers.progress(
                balance: profile.balance,
                lifetimeEarned: profile.lifetimeEarned,
              ),
              minHeight: 8,
              backgroundColor: colors.primaryContainer,
              color: colors.primary,
            ),
          ),
          Gaps.h8,
          Text(
            tier.next == null
                ? (isArabic ? 'انت في أعلى مستوى' : 'You are at the top tier')
                : (isArabic
                      ? 'باقي $toNext نقطة وتوصل '
                            '${tier.next!.label(isArabic: true)}'
                      : '$toNext points to '
                            '${tier.next!.label(isArabic: false)}'),
            style: context.textStyles.bodySmall.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          Gaps.h8,
          // Real perks only — exactly what checkout applies.
          Text(() {
            final freeLimit = tier.freeDeliveryThreshold.toInt();
            if (isArabic) {
              final goldPerk = tier == LoyaltyTier.gold
                  ? '، وتوصيل مجاني من $freeLimit جنيه من غير كوبون'
                  : '';
              return 'مزاياك: نقاط ×${tier.earnMultiplier} على كل طلب$goldPerk';
            }
            final goldPerk = tier == LoyaltyTier.gold
                ? ', free delivery from $freeLimit EGP without a coupon'
                : '';
            return 'Your perks: x${tier.earnMultiplier} '
                'points on every order$goldPerk';
          }(), style: context.textStyles.bodyMedium),
          if (_coupons.isNotEmpty) ...[
            Gaps.h16,
            Text(
              isArabic ? 'كوبوناتي' : 'My coupons',
              style: context.textStyles.titleMedium,
            ),
            Gaps.h8,
            SizedBox(
              height: 76,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _coupons.length,
                separatorBuilder: (_, _) => Gaps.w8,
                itemBuilder: (context, index) {
                  final coupon = _coupons[index];
                  return Container(
                    width: 170,
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: coupon.used
                          ? colors.surfaceVariant
                          : colors.primaryContainer,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: colors.accent),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          children: [
                            FakahaniIcon(
                              FakahaniIconKind.coupon,
                              size: 18,
                              color: colors.primary,
                            ),
                            Gaps.w4,
                            Expanded(
                              child: Text(
                                coupon.title(isArabic: isArabic),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.textStyles.bodyMedium.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Text(
                          coupon.used
                              ? (isArabic ? 'اتستخدم' : 'Used')
                              : coupon.code,
                          style: context.textStyles.bodySmall,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
          Gaps.h16,
          Text(
            isArabic ? 'ادعُ صاحبك' : 'Invite a friend',
            style: context.textStyles.titleMedium,
          ),
          Gaps.h4,
          Text(
            isArabic
                ? 'انت وصاحبك كل واحد يكسب ${ReferralRules.rewardPoints} نقطة'
                : 'You both earn ${ReferralRules.rewardPoints} points',
            style: context.textStyles.bodySmall.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          Gaps.h8,
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                  child: Text(
                    _myCode ?? '…',
                    textAlign: TextAlign.center,
                    style: context.textStyles.titleMedium.copyWith(
                      color: colors.primary,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
              ),
              Gaps.w8,
              IconButton.filled(
                key: const ValueKey('referral-copy-button'),
                tooltip: isArabic ? 'انسخ الكود' : 'Copy code',
                onPressed: _myCode == null
                    ? null
                    : () async {
                        await Clipboard.setData(
                          ClipboardData(
                            text: ReferralRules.shareText(
                              code: _myCode!,
                              isArabic: isArabic,
                            ),
                          ),
                        );
                        if (context.mounted) {
                          context.showSuccessSnackBar(
                            isArabic
                                ? 'اتنسخ، ابعته لصاحبك'
                                : 'Copied — send it to a friend',
                          );
                        }
                      },
                icon: const Icon(Icons.copy),
              ),
            ],
          ),
          Gaps.h12,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AppTextField(
                  key: const ValueKey('referral-code-field'),
                  controller: _referralController,
                  labelText: isArabic ? 'كود صاحبك' : "Friend's code",
                  hintText: 'FAK-XXXXXX',
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => unawaited(_redeem()),
                ),
              ),
              Gaps.w8,
              FilledButton(
                key: const ValueKey('referral-redeem-button'),
                onPressed: _redeeming ? null : _redeem,
                child: Text(isArabic ? 'فعّل' : 'Redeem'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
