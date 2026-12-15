import 'dart:async';

import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/navigation_extension.dart';
import 'package:fakahani/core/helpers/extensions/snack_bar_extension.dart';
import 'package:fakahani/core/helpers/functions/get_user.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/theming/app_text_styles.dart';
import 'package:fakahani/core/widgets/app_button.dart';
import 'package:fakahani/core/widgets/app_state_view.dart';
import 'package:fakahani/core/widgets/custom_cached_network_image.dart';
import 'package:fakahani/core/widgets/custom_secondary_app_bar.dart';
import 'package:fakahani/core/widgets/product_labels.dart';
import 'package:fakahani/features/checkout/domain/entities/delivery_slot.dart';
import 'package:fakahani/features/checkout/domain/entities/order_preview_entity.dart';
import 'package:fakahani/features/checkout/domain/entities/order_status.dart';
import 'package:fakahani/features/checkout/presentation/logic/order_cubit/order_cubit.dart';
import 'package:fakahani/features/checkout/presentation/logic/order_cubit/order_state.dart';
import 'package:fakahani/features/checkout/presentation/views/widgets/delivery_slot_selector.dart';
import 'package:fakahani/features/checkout/presentation/views/widgets/order_status_timeline.dart';
import 'package:fakahani/features/general_settings/presentation/views/widgets/courier_tracking_card.dart';
import 'package:fakahani/features/general_settings/presentation/views/widgets/reorder_button.dart';
import 'package:fakahani/features/review/presentation/view/widgets/delivered_reviews_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' hide TextDirection;

/// Live order tracking: status timeline, items, price
/// breakdown (subtotal + fixed 60 delivery, cash on delivery),
/// address and slot, plus cancel / edit while the order is
/// still before preparation. Data streams from Firestore via
/// [OrderCubit.watchUserOrders]; pull-to-refresh refetches.
class OrderDetailsView extends StatelessWidget {
  const OrderDetailsView({super.key, required this.order});

  /// The order as tapped; the live stream replaces it as soon
  /// as it emits, so a status change shows without leaving.
  final OrderPreviewEntity order;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customSecondaryAppBar(
        context,
        title: context.localization.order_details,
      ),
      body: BlocBuilder<OrderCubit, OrderState>(
        builder: (context, state) {
          var current = order;
          if (state is OrdersLoaded) {
            for (final candidate in state.orders) {
              if (candidate.orderId == order.orderId) {
                current = candidate;
                break;
              }
            }
          }
          return RefreshIndicator(
            onRefresh: () async {
              final userId = tryGetUserId();
              if (userId != null) {
                await context.read<OrderCubit>().fetchUserOrders(userId);
              }
            },
            child: _OrderDetailsBody(order: current),
          );
        },
      ),
    );
  }
}

class _OrderDetailsBody extends StatelessWidget {
  const _OrderDetailsBody({required this.order});

  final OrderPreviewEntity order;

  String _money(BuildContext context, double value) {
    final formatted = value % 1 == 0
        ? value.toInt().toString()
        : value.toStringAsFixed(2);
    return '$formatted ${context.localization.egp}';
  }

  @override
  Widget build(BuildContext context) {
    final localization = context.localization;
    final colors = context.colors;
    final slot = DeliverySlots.fromId(order.deliverySlotId);
    final address = order.shippingAddress;
    final dateLabel = DateFormat.yMMMd(
      Localizations.localeOf(context).languageCode,
    ).format(order.date);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(() {
                final shortId = order.orderId.length > 8
                    ? order.orderId.substring(0, 8)
                    : order.orderId;
                return '${localization.order_number} #$shortId';
              }(), style: context.textStyles.titleMedium),
            ),
            OrderStatusChip(status: order.orderStatus),
          ],
        ),
        Gaps.h4,
        Text(
          '${localization.order_placed_on} $dateLabel',
          style: context.textStyles.bodyMedium.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        Gaps.h20,
        _SectionCard(
          title: localization.track_order,
          child: OrderStatusTimeline(status: order.orderStatus),
        ),
        Gaps.h16,
        CourierTrackingCard(order: order),
        Gaps.h16,
        _SectionCard(
          title: localization.order_items,
          child: Column(
            children: [
              for (final product in order.orderProducts)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        child: SizedBox(
                          width: 48,
                          height: 48,
                          child: CustomCachedNetworkImageWidget(
                            imageURL: product.imageUrl,
                          ),
                        ),
                      ),
                      Gaps.w12,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.nameFor(
                                isArabic: isArabicLocale(context),
                              ),
                              style: context.textStyles.bodyLarge.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              () {
                                final unitText = product.unit == null
                                    ? ''
                                    : ' · ${unitLabel(context, product.unit!)}';
                                final ripeness = ripenessLabel(
                                  context,
                                  product.ripeness,
                                );
                                return '${localization.quantity}: '
                                    '${product.quantity} · $ripeness$unitText';
                              }(),
                              style: context.textStyles.bodySmall.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        _money(context, product.price * product.quantity),
                        style: context.textStyles.labelLarge,
                      ),
                    ],
                  ),
                ),
              const Divider(),
              _BreakdownRow(
                label: localization.subtotal,
                value: _money(context, order.subtotal),
              ),
              if (order.couponDiscount > 0)
                _BreakdownRow(
                  label: order.couponCode == null
                      ? localization.coupon_discount
                      : '${localization.coupon_discount} '
                            '(${order.couponCode})',
                  value: '-${_money(context, order.couponDiscount)}',
                ),
              if (order.pointsRedeemed > 0)
                _BreakdownRow(
                  label: localization.loyalty_discount,
                  value: '-${_money(context, order.pointsRedeemed.toDouble())}',
                ),
              _BreakdownRow(
                label: () {
                  final zone = order.deliveryZoneNameFor(
                    isArabic: isArabicLocale(context),
                  );
                  return zone == null
                      ? localization.delivery_fee
                      : '${localization.delivery_fee} ($zone)';
                }(),
                value: _money(context, order.deliveryFee),
              ),
              if (order.giftWrapping || order.giftWrappingFee > 0)
                _BreakdownRow(
                  label: isArabicLocale(context)
                      ? 'تغليف الهدايا'
                      : 'Gift wrapping',
                  value: _money(context, order.giftWrappingFee),
                ),
              _BreakdownRow(
                label: localization.total,
                value: _money(context, order.totalPrice),
                isTotal: true,
              ),
              Gaps.h8,
              Row(
                children: [
                  Icon(
                    Icons.payments_outlined,
                    size: 18,
                    color: colors.primary,
                  ),
                  Gaps.w8,
                  Text(
                    localization.cash_on_delivery,
                    style: context.textStyles.bodyMedium.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Gaps.h16,
        _SectionCard(
          title: localization.delivery_address,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (address != null && address.summary.isNotEmpty)
                Text(address.summary, style: context.textStyles.bodyLarge)
              else
                Text(
                  localization.address_not_available,
                  style: context.textStyles.bodyMedium.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              if (address?.phone != null &&
                  address!.phone!.trim().isNotEmpty) ...[
                Gaps.h4,
                Text(
                  address.phone!,
                  style: context.textStyles.bodyMedium.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
              Gaps.h12,
              Row(
                children: [
                  Icon(
                    Icons.schedule_outlined,
                    size: 18,
                    color: colors.primary,
                  ),
                  Gaps.w8,
                  Expanded(
                    child: Text(
                      slot == null
                          ? localization.delivery_slot_not_set
                          : deliverySlotLabel(context, slot),
                      style: context.textStyles.bodyLarge,
                    ),
                  ),
                ],
              ),
              if (order.deliveryZoneNameFor(
                    isArabic: isArabicLocale(context),
                  ) !=
                  null) ...[
                Gaps.h8,
                Row(
                  children: [
                    Icon(
                      Icons.local_shipping_outlined,
                      size: 18,
                      color: colors.primary,
                    ),
                    Gaps.w8,
                    Expanded(
                      child: Text(() {
                        final isAr = isArabicLocale(context);
                        final label = isAr ? 'منطقة التوصيل' : 'Delivery zone';
                        final name = order.deliveryZoneNameFor(isArabic: isAr);
                        return '$label: $name';
                      }(), style: context.textStyles.bodyLarge),
                    ),
                  ],
                ),
              ],
              if (order.addressNote != null &&
                  order.addressNote!.trim().isNotEmpty) ...[
                Gaps.h8,
                Text(
                  '${localization.address_note}: ${order.addressNote}',
                  style: context.textStyles.bodyMedium.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (order.isGift ||
            order.pointsEarned > 0 ||
            order.pointsRedeemed > 0) ...[
          Gaps.h16,
          _SectionCard(
            title: localization.coupon_and_points,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (order.isGift) ...[
                  Text(
                    '${localization.gift_order}: '
                    '${order.giftRecipientName ?? ''}',
                    style: context.textStyles.bodyLarge.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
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
                  if (order.giftWrapping) ...[
                    Gaps.h4,
                    Text(() {
                      final label = isArabicLocale(context)
                          ? 'تغليف الهدايا'
                          : 'Gift wrapping';
                      final fee = _money(context, order.giftWrappingFee);
                      return '$label: $fee';
                    }(), style: context.textStyles.bodyMedium),
                  ],
                ],
                if (order.pointsRedeemed > 0) ...[
                  Gaps.h4,
                  Text(
                    '${localization.loyalty_discount}: '
                    '${order.pointsRedeemed} '
                    '${localization.points_unit}',
                    style: context.textStyles.bodyMedium,
                  ),
                ],
                if (order.pointsEarned > 0) ...[
                  Gaps.h4,
                  Text(
                    '${localization.loyalty_earned}: '
                    '+${order.pointsEarned} '
                    '${localization.points_unit}',
                    style: context.textStyles.bodyMedium,
                  ),
                ],
              ],
            ),
          ),
        ],
        if (order.orderStatus == OrderStatus.delivered) ...[
          Gaps.h16,
          DeliveredReviewsSection(order: order),
        ],
        Gaps.h20,
        ReorderButton(order: order),
        Gaps.h12,
        if (order.canEdit || order.canCancel) ...[
          AppButton.outlined(
            key: const ValueKey('edit-order-button'),
            label: localization.edit_order,
            icon: Icons.edit_outlined,
            onPressed: () => _showEditSheet(context),
          ),
          Gaps.h12,
          AppButton.text(
            key: const ValueKey('cancel-order-button'),
            label: localization.cancel_order,
            onPressed: () => _confirmCancel(context),
          ),
        ] else if (!order.orderStatus.isTerminal)
          Text(
            localization.order_not_editable,
            textAlign: TextAlign.center,
            style: context.textStyles.bodyMedium.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        Gaps.h24,
      ],
    );
  }

  Future<void> _confirmCancel(BuildContext context) async {
    final localization = context.localization;
    final cubit = context.read<OrderCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(localization.cancel_order),
        content: Text(localization.cancel_order_confirmation),
        actions: [
          TextButton(
            key: const ValueKey('cancel-order-keep'),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(localization.cancel),
          ),
          TextButton(
            key: const ValueKey('cancel-order-confirm'),
            style: TextButton.styleFrom(
              foregroundColor: dialogContext.colors.error,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(localization.cancel_order),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final userId = tryGetUserId();
    if (userId == null) return;
    final done = await cubit.cancelOrder(
      orderId: order.orderId,
      userId: userId,
    );
    if (!context.mounted) return;
    context.showSnackBar(
      done
          ? localization.order_cancelled_success
          : localization.cancel_order_failed,
    );
    if (done) {
      // The stream usually updates in place; refetch as well so
      // the cancelled state shows even without a live stream.
      unawaited(cubit.fetchUserOrders(userId));
    }
  }

  void _showEditSheet(BuildContext context) {
    final cubit = context.read<OrderCubit>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => _EditOrderSheet(
        order: order,
        onSave: (slot, note) async {
          final userId = tryGetUserId();
          if (userId == null) return false;
          final done = await cubit.updateOrderDelivery(
            orderId: order.orderId,
            userId: userId,
            deliverySlotId: slot.id,
            addressNote: note,
          );
          if (done) unawaited(cubit.fetchUserOrders(userId));
          return done;
        },
      ),
    );
  }
}

class _EditOrderSheet extends StatefulWidget {
  const _EditOrderSheet({required this.order, required this.onSave});

  final OrderPreviewEntity order;
  final Future<bool> Function(DeliverySlot slot, String note) onSave;

  @override
  State<_EditOrderSheet> createState() => _EditOrderSheetState();
}

class _EditOrderSheetState extends State<_EditOrderSheet> {
  late DeliverySlot _slot;
  late final TextEditingController _noteController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _slot = DeliverySlots.resolveSelection(
      widget.order.deliverySlotId,
      DateTime.now(),
    );
    _noteController = TextEditingController(
      text: widget.order.addressNote ?? '',
    );
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localization = context.localization;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          AppSpacing.md + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                localization.edit_order,
                style: context.textStyles.titleLarge,
              ),
              Gaps.h16,
              DeliverySlotSelector(
                selected: _slot,
                onSelected: (slot) => setState(() => _slot = slot),
              ),
              Gaps.h16,
              TextField(
                key: const ValueKey('address-note-field'),
                controller: _noteController,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: localization.address_note,
                  hintText: localization.address_note_hint,
                  border: const OutlineInputBorder(),
                ),
              ),
              Gaps.h20,
              AppButton.primary(
                key: const ValueKey('save-order-edit-button'),
                label: localization.save_changes,
                isLoading: _isSaving,
                onPressed: _isSaving
                    ? null
                    : () async {
                        setState(() => _isSaving = true);
                        final done = await widget.onSave(
                          _slot,
                          _noteController.text.trim(),
                        );
                        if (!context.mounted) return;
                        setState(() => _isSaving = false);
                        if (done) {
                          context.pop();
                          context.showSnackBar(localization.order_updated);
                        } else {
                          context.showSnackBar(
                            localization.order_update_failed,
                          );
                        }
                      },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: context.textStyles.titleMedium),
          Gaps.h12,
          child,
        ],
      ),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({
    required this.label,
    required this.value,
    this.isTotal = false,
  });

  final String label;
  final String value;
  final bool isTotal;

  @override
  Widget build(BuildContext context) {
    final style = isTotal
        ? context.textStyles.titleMedium
        : context.textStyles.bodyLarge;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(value, style: style),
        ],
      ),
    );
  }
}

/// Shown when the details route is opened without an order
/// argument (should not happen from the app's own navigation).
class OrderDetailsMissingView extends StatelessWidget {
  const OrderDetailsMissingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customSecondaryAppBar(
        context,
        title: context.localization.order_details,
      ),
      body: AppStateView.error(
        title: context.localization.something_went_wrong,
      ),
    );
  }
}
