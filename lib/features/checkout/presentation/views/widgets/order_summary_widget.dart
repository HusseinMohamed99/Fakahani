import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/logic/product_filter/product_filter.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/theming/app_text_styles.dart';
import 'package:fakahani/core/widgets/app_section_header.dart';
import 'package:fakahani/core/widgets/product_labels.dart';
import 'package:fakahani/features/checkout/domain/entities/order_entity.dart';
import 'package:fakahani/features/checkout/presentation/views/widgets/cart_price_breakdown.dart';
import 'package:fakahani/features/checkout/presentation/views/widgets/delivery_slot_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Step 3 summary: every item with quantity and line total, the
/// shared price breakdown, cash on delivery, and the chosen
/// delivery slot. The address card sits below this widget.
class OrderSummaryWidget extends StatelessWidget {
  const OrderSummaryWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final localization = context.localization;
    final colors = context.colors;
    final order = context.read<OrderEntity>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSectionHeader(title: localization.order_summary),
        Gaps.h12,
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: colors.border),
          ),
          child: Column(
            children: [
              for (final item in order.cartEntity.cartItems) ...[
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            () {
                              final name = item.productEntity.nameFor(
                                isArabic: isArabicLocale(context),
                              );
                              return '$name × ${item.quantity}';
                            }(),
                            style: context.textStyles.bodyMedium,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '${ripenessLabel(context, item.ripeness)}'
                            ' · ${unitLabel(context, item.effectiveUnit)}',
                            style: context.textStyles.bodySmall.copyWith(
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Gaps.w12,
                    Text(
                      '${formatPriceValue(item.calculateTotalPrice())} '
                      '${localization.egp}',
                      style: context.textStyles.bodyMedium.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                Gaps.h8,
              ],
              const Divider(height: AppSpacing.md),
              _infoRow(
                context,
                Icons.payments_outlined,
                localization.payment_method,
                localization.cash_on_delivery,
              ),
              if (order.isGift) ...[
                Gaps.h8,
                _infoRow(
                  context,
                  Icons.card_giftcard_outlined,
                  localization.gift_order,
                  order.giftRecipientName?.trim().isNotEmpty == true
                      ? order.giftRecipientName!.trim()
                      : localization.gift_recipient,
                ),
                if (order.giftMessage?.trim().isNotEmpty == true) ...[
                  Gaps.h4,
                  Text(
                    order.giftMessage!.trim(),
                    style: context.textStyles.bodyMedium.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
              if (order.pointsEarned > 0) ...[
                Gaps.h8,
                _infoRow(
                  context,
                  Icons.stars_outlined,
                  localization.loyalty_points,
                  '+${order.pointsEarned} '
                  '${localization.points_unit}',
                ),
              ],
              if (order.deliveryZone != null) ...[
                Gaps.h8,
                _infoRow(
                  context,
                  Icons.local_shipping_outlined,
                  isArabicLocale(context) ? 'منطقة التوصيل' : 'Delivery zone',
                  order.deliveryZone!.nameFor(
                    isArabic: isArabicLocale(context),
                  ),
                ),
              ],
              if (order.deliverySlot != null) ...[
                Gaps.h8,
                _infoRow(
                  context,
                  Icons.schedule_outlined,
                  localization.delivery_time,
                  deliverySlotLabel(context, order.deliverySlot!),
                ),
              ],
            ],
          ),
        ),
        Gaps.h12,
        CartPriceBreakdown(
          cart: order.cartEntity,
          couponDiscount: order.couponDiscount,
          loyaltyDiscount: order.pointsRedeemed.toDouble(),
          couponCode: order.couponCode,
          breakdownOverride: order.breakdown,
          deliveryZoneName: order.deliveryZone?.nameFor(
            isArabic: isArabicLocale(context),
          ),
          giftWrapping: order.isGift && order.giftWrapping,
        ),
      ],
    );
  }

  Widget _infoRow(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) {
    return Row(
      children: [
        Icon(icon, size: 20, color: context.colors.primary),
        Gaps.w8,
        Expanded(child: Text(label, style: context.textStyles.bodyMedium)),
        Text(
          value,
          style: context.textStyles.bodyMedium.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
