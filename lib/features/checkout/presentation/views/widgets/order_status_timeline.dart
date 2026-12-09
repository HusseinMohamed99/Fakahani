import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/theming/app_text_styles.dart';
import 'package:fakahani/features/checkout/domain/entities/order_status.dart';
import 'package:flutter/material.dart';

/// Localized label for an order status, shared by the orders
/// list, details timeline and notifications center.
extension OrderStatusLabel on OrderStatus {
  String label(BuildContext context) {
    final localization = context.localization;
    return switch (this) {
      OrderStatus.received => localization.order_status_received,
      OrderStatus.preparing => localization.order_status_preparing,
      OrderStatus.onTheWay => localization.order_status_on_the_way,
      OrderStatus.delivered => localization.order_status_delivered,
      OrderStatus.cancelled => localization.order_status_cancelled,
    };
  }

  IconData get icon => switch (this) {
        OrderStatus.received => Icons.receipt_long_outlined,
        OrderStatus.preparing => Icons.shopping_basket_outlined,
        OrderStatus.onTheWay => Icons.delivery_dining_outlined,
        OrderStatus.delivered => Icons.check_circle_outline,
        OrderStatus.cancelled => Icons.cancel_outlined,
      };
}

/// Vertical received → preparing → on the way → delivered
/// timeline. A cancelled order shows a terminal banner instead
/// of steps, so it never looks like it is still progressing.
class OrderStatusTimeline extends StatelessWidget {
  const OrderStatusTimeline({super.key, required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    if (status == OrderStatus.cancelled) {
      return Container(
        key: const ValueKey('order-cancelled-banner'),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: colors.surfaceVariant,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: colors.border),
        ),
        child: Row(
          children: [
            Icon(Icons.cancel_outlined, color: colors.error),
            Gaps.w12,
            Expanded(
              child: Text(
                status.label(context),
                style: context.textStyles.titleMedium.copyWith(
                  color: colors.error,
                ),
              ),
            ),
          ],
        ),
      );
    }
    final currentStep = status.stepIndex;
    return Column(
      key: const ValueKey('order-status-timeline'),
      children: [
        for (var i = 0; i < OrderStatus.timelineSteps.length; i++)
          _TimelineStep(
            status: OrderStatus.timelineSteps[i],
            isDone: i < currentStep,
            isCurrent: i == currentStep,
            isLast: i == OrderStatus.timelineSteps.length - 1,
          ),
      ],
    );
  }
}

class _TimelineStep extends StatelessWidget {
  const _TimelineStep({
    required this.status,
    required this.isDone,
    required this.isCurrent,
    required this.isLast,
  });

  final OrderStatus status;
  final bool isDone;
  final bool isCurrent;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final reached = isDone || isCurrent;
    final dotColor = reached ? colors.primary : colors.border;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: isCurrent
                      ? colors.primary
                      : reached
                          ? colors.primaryContainer
                          : colors.surfaceVariant,
                  shape: BoxShape.circle,
                  border: Border.all(color: dotColor),
                ),
                child: Icon(
                  isDone ? Icons.check_rounded : status.icon,
                  size: 18,
                  color: isCurrent
                      ? colors.onPrimary
                      : reached
                          ? colors.primary
                          : colors.onSurfaceVariant,
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: isDone ? colors.primary : colors.border,
                  ),
                ),
            ],
          ),
          Gaps.w12,
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                top: AppSpacing.xs,
                bottom: isLast ? 0 : AppSpacing.lg,
              ),
              child: Text(
                status.label(context),
                style: context.textStyles.bodyLarge.copyWith(
                  fontWeight:
                      isCurrent ? FontWeight.w800 : FontWeight.w400,
                  color: reached
                      ? colors.onSurface
                      : colors.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Small status pill used on order cards and notifications.
class OrderStatusChip extends StatelessWidget {
  const OrderStatusChip({super.key, required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isCancelled = status == OrderStatus.cancelled;
    final isDelivered = status == OrderStatus.delivered;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: isCancelled
            ? colors.surfaceVariant
            : isDelivered
                ? colors.accent
                : colors.primaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        status.label(context),
        style: context.textStyles.bodySmall.copyWith(
          fontWeight: FontWeight.w700,
          color: isCancelled
              ? colors.error
              : isDelivered
                  ? colors.onAccent
                  : colors.onPrimaryContainer,
        ),
      ),
    );
  }
}
