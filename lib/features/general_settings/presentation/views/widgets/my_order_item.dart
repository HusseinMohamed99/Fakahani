import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/navigation_extension.dart';
import 'package:fakahani/core/routing/routes.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/theming/app_text_styles.dart';
import 'package:fakahani/features/checkout/domain/entities/order_preview_entity.dart';
import 'package:fakahani/features/checkout/presentation/views/widgets/order_status_timeline.dart';
import 'package:fakahani/features/general_settings/presentation/views/widgets/reorder_button.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;

/// One order in the orders list. Tapping opens live tracking
/// (order details). Status, item count and total all come from
/// the stored order — no invented tracking dates.
class MyOrderItem extends StatelessWidget {
  const MyOrderItem({super.key, required this.order});

  final OrderPreviewEntity order;

  @override
  Widget build(BuildContext context) {
    final localization = context.localization;
    final colors = context.colors;
    final dateLabel = DateFormat.yMMMd(
      Localizations.localeOf(context).languageCode,
    ).format(order.date);
    final total = order.totalPrice % 1 == 0
        ? order.totalPrice.toInt().toString()
        : order.totalPrice.toStringAsFixed(2);
    return Card(
      margin: EdgeInsets.zero,
      color: colors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: colors.border),
      ),
      child: InkWell(
        key: ValueKey('order-item-${order.orderId}'),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        onTap: () {
          context.pushNamed(
            Routes.orderDetailsView,
            arguments: order,
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  order.orderStatus.icon,
                  color: colors.primary,
                ),
              ),
              Gaps.w12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${localization.order_number} '
                            '#${order.orderId.length > 8 ? order.orderId.substring(0, 8) : order.orderId}',
                            style: context.textStyles.titleMedium,
                          ),
                        ),
                        OrderStatusChip(status: order.orderStatus),
                      ],
                    ),
                    Gaps.h4,
                    Text(
                      '${localization.order_placed_on} $dateLabel',
                      style: context.textStyles.bodySmall.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    Gaps.h8,
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${localization.quantity}: '
                          '${order.totalQuantity}',
                          style: context.textStyles.bodyMedium.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        Text(
                          '$total ${localization.egp}',
                          style: context.textStyles.price.copyWith(
                            color: colors.primary,
                          ),
                        ),
                      ],
                    ),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: ReorderButton(
                        order: order,
                        compact: true,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
