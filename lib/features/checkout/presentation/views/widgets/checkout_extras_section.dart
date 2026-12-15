import 'dart:async';

import 'package:fakahani/core/di/dependency_injection.dart';
import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/logic/product_filter/product_filter.dart'
    show formatPriceValue;
import 'package:fakahani/core/networking/firebase/database_service.dart';
import 'package:fakahani/core/repos/orders_repo/orders_repo.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/theming/app_text_styles.dart';
import 'package:fakahani/core/widgets/app_section_header.dart';
import 'package:fakahani/core/widgets/app_text_field.dart';
import 'package:fakahani/features/checkout/domain/entities/checkout_rewards.dart';
import 'package:fakahani/features/checkout/domain/entities/order_entity.dart';
import 'package:fakahani/features/storefront/data/storefront_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Checkout extras (step 3): coupon entry, loyalty redemption
/// and the gift toggle. Mutates the shared [OrderEntity] and
/// calls [onChanged] so the summary/breakdown rebuild.
/// Coupons come from Firestore only; an unknown code shows an
/// invalid-code message and changes nothing.
class CheckoutExtrasSection extends StatefulWidget {
  const CheckoutExtrasSection({super.key, required this.onChanged});

  final VoidCallback onChanged;

  @override
  State<CheckoutExtrasSection> createState() => _CheckoutExtrasSectionState();
}

class _CheckoutExtrasSectionState extends State<CheckoutExtrasSection> {
  final _couponController = TextEditingController();
  final _recipientController = TextEditingController();
  final _messageController = TextEditingController();
  bool _applying = false;
  String? _couponError;
  int? _balance;
  bool _redeem = false;

  /// True once the admin gift-wrapping fee was read; before
  /// that the UI makes no claim about the fee.
  bool _giftFeeLoaded = false;

  OrderEntity get _order => context.read<OrderEntity>();

  @override
  void initState() {
    super.initState();
    unawaited(_loadBalance());
    unawaited(_loadGiftWrappingFee());
  }

  Future<void> _loadGiftWrappingFee() async {
    double fee = 0;
    if (getIt.isRegistered<StorefrontStore>()) {
      fee = await getIt<StorefrontStore>().loadGiftWrappingFee();
    } else if (getIt.isRegistered<DatabaseServices>()) {
      fee = await StorefrontStore(
        getIt<DatabaseServices>(),
      ).loadGiftWrappingFee();
    }
    if (!mounted) return;
    _order.giftWrappingFeeRate = fee;
    setState(() => _giftFeeLoaded = true);
    widget.onChanged();
  }

  @override
  void dispose() {
    _couponController.dispose();
    _recipientController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _loadBalance() async {
    final profile = await getIt<OrdersRepo>().getLoyaltyProfile(_order.userID);
    if (!mounted) return;
    // Tier drives earn multiplier + gold free-delivery
    // threshold in the shared order math.
    _order.loyaltyTier = profile.tier;
    setState(() => _balance = profile.balance);
    widget.onChanged();
  }

  int get _redeemable => LoyaltyRules.redeemablePoints(
    balance: _balance ?? 0,
    subtotalAfterCoupon: _order.subtotal - _order.couponDiscount,
  );

  void _syncRedeem() {
    _order.pointsRedeemed = _redeem ? _redeemable : 0;
    if (_order.pointsRedeemed == 0) _redeem = false;
  }

  Future<void> _applyCoupon() async {
    final localization = context.localization;
    final code = Coupon.normalizeCode(_couponController.text);
    if (code.isEmpty) {
      setState(() => _couponError = localization.coupon_invalid);
      return;
    }
    setState(() {
      _applying = true;
      _couponError = null;
    });
    final coupon = await getIt<OrdersRepo>().getCoupon(
      code,
      userId: _order.userID,
    );
    if (!mounted) return;
    final result =
        coupon?.validate(subtotal: _order.subtotal) ??
        const CouponResult(CouponStatus.notFound);
    setState(() => _applying = false);
    if (!result.isValid) {
      setState(() {
        _couponError = switch (result.status) {
          CouponStatus.expired => localization.coupon_expired,
          CouponStatus.belowMinimum => localization.coupon_below_minimum,
          CouponStatus.inactive => localization.coupon_inactive,
          _ => localization.coupon_invalid,
        };
      });
      return;
    }
    _order.couponCode = coupon!.code;
    _order.couponDiscount = result.discount;
    _syncRedeem();
    setState(() {});
    widget.onChanged();
  }

  void _removeCoupon() {
    _order.couponCode = null;
    _order.couponDiscount = 0;
    _couponController.clear();
    _syncRedeem();
    setState(() => _couponError = null);
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final localization = context.localization;
    final colors = context.colors;
    final order = _order;
    final balance = _balance;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSectionHeader(title: localization.coupon_and_points),
        Gaps.h12,
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: colors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (order.couponCode == null) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: AppTextField(
                        key: const ValueKey('coupon-code-field'),
                        controller: _couponController,
                        labelText: localization.coupon_code,
                        hintText: localization.coupon_code_hint,
                        prefixIcon: const Icon(Icons.local_offer_outlined),
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) {
                          unawaited(_applyCoupon());
                        },
                      ),
                    ),
                    Gaps.w8,
                    FilledButton(
                      key: const ValueKey('coupon-apply-button'),
                      onPressed: _applying ? null : _applyCoupon,
                      child: _applying
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(localization.apply_coupon),
                    ),
                  ],
                ),
                if (_couponError != null) ...[
                  Gaps.h8,
                  Text(
                    _couponError!,
                    style: context.textStyles.bodyMedium.copyWith(
                      color: colors.error,
                    ),
                  ),
                ],
              ] else
                Row(
                  children: [
                    Icon(Icons.local_offer, color: colors.success, size: 20),
                    Gaps.w8,
                    Expanded(
                      child: Text(
                        '${localization.coupon_applied}: '
                        '${order.couponCode}',
                        style: context.textStyles.bodyLarge.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    TextButton(
                      key: const ValueKey('coupon-remove-button'),
                      onPressed: _removeCoupon,
                      child: Text(localization.remove_coupon),
                    ),
                  ],
                ),
              const Divider(height: AppSpacing.lg),
              if (balance == null)
                const Center(child: CircularProgressIndicator())
              else if (balance <= 0)
                Text(
                  localization.loyalty_no_points,
                  style: context.textStyles.bodyMedium.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                )
              else ...[
                SwitchListTile(
                  key: const ValueKey('loyalty-redeem-switch'),
                  contentPadding: EdgeInsets.zero,
                  value: _redeem,
                  onChanged: _redeemable <= 0
                      ? null
                      : (value) {
                          setState(() {
                            _redeem = value;
                            _syncRedeem();
                          });
                          widget.onChanged();
                        },
                  title: Text(
                    '${localization.loyalty_points}: $balance '
                    '${localization.points_unit}',
                    style: context.textStyles.bodyLarge.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(
                    _redeemable > 0
                        ? '${localization.loyalty_redeem_hint} '
                              '$_redeemable '
                              '${localization.points_unit}'
                        : localization.loyalty_below_minimum,
                  ),
                ),
              ],
              Gaps.h4,
              Text(
                localization.loyalty_explanation,
                style: context.textStyles.bodySmall.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const Divider(height: AppSpacing.lg),
              SwitchListTile(
                key: const ValueKey('gift-switch'),
                contentPadding: EdgeInsets.zero,
                value: order.isGift,
                onChanged: (value) {
                  setState(() {
                    order.isGift = value;
                    if (value) order.giftWrapping = true;
                    if (!value) {
                      order.giftRecipientName = null;
                      order.giftMessage = null;
                    }
                  });
                  widget.onChanged();
                },
                title: Text(
                  localization.gift_order,
                  style: context.textStyles.bodyLarge.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: Text(localization.gift_order_hint),
              ),
              if (order.isGift) ...[
                SwitchListTile(
                  key: const ValueKey('gift-wrapping-switch'),
                  contentPadding: EdgeInsets.zero,
                  value: order.giftWrapping,
                  onChanged: (value) {
                    setState(() => order.giftWrapping = value);
                    widget.onChanged();
                  },
                  title: Text(
                    Localizations.localeOf(context).languageCode == 'ar'
                        ? 'تغليف الهدية'
                        : 'Gift wrapping',
                    style: context.textStyles.bodyLarge.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(
                    !_giftFeeLoaded
                        ? localization.gift_order_hint
                        : order.giftWrappingFeeRate > 0
                        ? () {
                            final isAr =
                                Localizations.localeOf(context).languageCode ==
                                'ar';
                            final label = isAr
                                ? 'رسوم التغليف'
                                : 'Wrapping fee';
                            final fee = formatPriceValue(
                              order.giftWrappingFeeRate,
                            );
                            return '$label: $fee ${localization.egp}';
                          }()
                        : (Localizations.localeOf(context).languageCode == 'ar'
                              ? 'التغليف مجاني'
                              : 'Wrapping is free'),
                  ),
                ),
                Gaps.h8,
                AppTextField(
                  key: const ValueKey('gift-recipient-field'),
                  controller: _recipientController,
                  labelText: localization.gift_recipient,
                  prefixIcon: const Icon(Icons.person_outline),
                  onChanged: (value) {
                    order.giftRecipientName = value;
                    widget.onChanged();
                  },
                ),
                Gaps.h12,
                AppTextField(
                  key: const ValueKey('gift-message-field'),
                  controller: _messageController,
                  labelText: localization.gift_message,
                  hintText: localization.gift_message_hint,
                  maxLines: 3,
                  onChanged: (value) {
                    order.giftMessage = value;
                    widget.onChanged();
                  },
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
