import 'package:fakahani/core/di/dependency_injection.dart';
import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/logic/product_filter/product_filter.dart';
import 'package:fakahani/core/remote_config/app_gate.dart';
import 'package:fakahani/core/remote_config/remote_config_service.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/theming/app_text_styles.dart';
import 'package:fakahani/features/checkout/domain/entities/checkout_rewards.dart';
import 'package:fakahani/features/home/domain/entities/cart_entity.dart';
import 'package:fakahani/features/storefront/data/storefront_store.dart';
import 'package:flutter/material.dart';

/// The one honest price breakdown, shared by the cart screen and
/// the checkout summary: subtotal, coupon/loyalty discounts when
/// applied, delivery fee (standard rule, or the chosen zone's
/// fee), gift-wrapping fee when wrapping is on, and the total.
/// The minimum order comes from Remote Config
/// `min_order_egp` (default 0 = no minimum, nothing shown);
/// when the owner sets one, the remaining amount to reach
/// it is shown clearly.
class CartPriceBreakdown extends StatelessWidget {
  const CartPriceBreakdown({
    super.key,
    required this.cart,
    this.couponDiscount = 0,
    this.loyaltyDiscount = 0,
    this.couponCode,
    this.breakdownOverride,
    this.deliveryZoneName,
    this.giftWrapping = false,
  });

  final CartEntity cart;
  final double couponDiscount;
  final double loyaltyDiscount;
  final String? couponCode;

  /// The checkout order's own breakdown (zone + gift wrapping
  /// included). The cart screen leaves this null and gets the
  /// standard-rule breakdown.
  final PriceBreakdown? breakdownOverride;

  /// Chosen zone name, shown on the delivery-fee row.
  final String? deliveryZoneName;

  /// Gift wrapping is on: its row shows even when the
  /// admin-set fee is 0 (free wrapping, said honestly).
  final bool giftWrapping;

  @override
  Widget build(BuildContext context) {
    final localization = context.localization;
    final colors = context.colors;
    final breakdown =
        breakdownOverride ??
        PriceBreakdown.compute(
          subtotal: cart.subtotal,
          couponDiscount: couponDiscount,
          loyaltyDiscount: loyaltyDiscount,
        );
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        children: [
          _row(
            context,
            localization.subtotal,
            '${formatPriceValue(cart.subtotal)} ${localization.egp}',
          ),
          if (breakdown.couponDiscount > 0) ...[
            Gaps.h8,
            _row(
              context,
              couponCode == null
                  ? localization.coupon_discount
                  : '${localization.coupon_discount} ($couponCode)',
              '-${formatPriceValue(breakdown.couponDiscount)} '
              '${localization.egp}',
            ),
          ],
          if (breakdown.loyaltyDiscount > 0) ...[
            Gaps.h8,
            _row(
              context,
              localization.loyalty_discount,
              '-${formatPriceValue(breakdown.loyaltyDiscount)} '
              '${localization.egp}',
            ),
          ],
          Gaps.h8,
          _row(
            context,
            deliveryZoneName == null
                ? localization.delivery_fee
                : '${localization.delivery_fee} ($deliveryZoneName)',
            breakdown.deliveryFee == 0 && cart.subtotal > 0
                ? localization.free_delivery
                : '${formatPriceValue(breakdown.deliveryFee)} '
                      '${localization.egp}',
          ),
          if (giftWrapping || breakdown.giftWrappingFee > 0) ...[
            Gaps.h8,
            _row(
              context,
              isArabic ? 'تغليف الهدايا' : 'Gift wrapping',
              breakdown.giftWrappingFee == 0
                  ? localization.free_delivery
                  : '${formatPriceValue(breakdown.giftWrappingFee)} '
                        '${localization.egp}',
            ),
          ],
          const Divider(height: AppSpacing.lg),
          _row(
            context,
            localization.total,
            '${formatPriceValue(breakdown.total)} '
            '${localization.egp}',
            emphasize: true,
          ),
          ValueListenableBuilder<AppRemoteConfig>(
            valueListenable: RemoteConfigService.config,
            builder: (context, config, _) {
              // Remote Config wins when set; otherwise the
              // admin in-app minimum (settings/store) applies.
              if (config.minOrderEgp > 0) {
                return _minOrderNotice(context, config.minOrderEgp);
              }
              if (!getIt.isRegistered<StorefrontStore>()) {
                return const SizedBox.shrink();
              }
              return FutureBuilder<double>(
                future: getIt<StorefrontStore>().loadMinOrderEgp(),
                builder: (context, snapshot) =>
                    _minOrderNotice(context, snapshot.data ?? 0),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _minOrderNotice(BuildContext context, double minOrderEgp) {
    final localization = context.localization;
    final remaining = cart.remainingForMinimumOrder(minOrderEgp);
    if (minOrderEgp <= 0 || remaining <= 0) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Text(
        '${localization.min_order_notice} '
        '${formatPriceValue(minOrderEgp)} '
        '${localization.egp} · '
        '${localization.min_order_remaining_prefix} '
        '${formatPriceValue(remaining)} '
        '${localization.egp} '
        '${localization.min_order_remaining_suffix}',
        style: context.textStyles.bodySmall.copyWith(
          color: context.colors.error,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _row(
    BuildContext context,
    String label,
    String value, {
    bool emphasize = false,
  }) {
    final style = emphasize
        ? context.textStyles.titleMedium
        : context.textStyles.bodyMedium;
    return Row(
      children: [
        Expanded(child: Text(label, style: style)),
        Text(
          value,
          style: style.copyWith(
            color: emphasize ? context.colors.primary : null,
            fontWeight: emphasize ? FontWeight.w800 : FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
