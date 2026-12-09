import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/logic/product_filter/product_filter.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/theming/app_text_styles.dart';
import 'package:fakahani/features/home/domain/entities/cart_entity.dart';
import 'package:flutter/material.dart';

/// The one honest price breakdown, shared by the cart screen and
/// the checkout summary: subtotal, fixed delivery fee, total.
/// [CartEntity.minOrderAmount] is 0 (no minimum-order rule
/// exists), so no minimum notice is shown or enforced.
class CartPriceBreakdown extends StatelessWidget {
  const CartPriceBreakdown({super.key, required this.cart});

  final CartEntity cart;

  @override
  Widget build(BuildContext context) {
    final localization = context.localization;
    final colors = context.colors;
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
          Gaps.h8,
          _row(
            context,
            localization.delivery_fee,
            '${formatPriceValue(CartEntity.deliveryFee)} ${localization.egp}',
          ),
          const Divider(height: AppSpacing.lg),
          _row(
            context,
            localization.total,
            '${formatPriceValue(cart.totalWithDelivery)} '
            '${localization.egp}',
            emphasize: true,
          ),
          if (CartEntity.minOrderAmount > 0 && !cart.meetsMinimumOrder) ...[
            Gaps.h8,
            Text(
              '${localization.min_order_notice} '
              '${formatPriceValue(CartEntity.minOrderAmount)} '
              '${localization.egp}',
              style: context.textStyles.bodySmall.copyWith(
                color: colors.error,
              ),
            ),
          ],
        ],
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
