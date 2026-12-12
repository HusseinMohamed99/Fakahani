import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/widgets/product_labels.dart' show isArabicLocale;
import 'package:fakahani/features/admin/presentation/logic/admin_cubit.dart';
import 'package:fakahani/features/admin/presentation/views/widgets/admin_form_widgets.dart';
import 'package:fakahani/features/checkout/data/model/order_product_model.dart';
import 'package:fakahani/features/checkout/domain/entities/order_preview_entity.dart';
import 'package:fakahani/features/checkout/domain/entities/order_status.dart';
import 'package:fakahani/core/widgets/scrollable_choice_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Admin orders: every order, status filter chips, details
/// (items, address, cash-on-delivery total) and status
/// changes through the legal OrderStatus transitions only,
/// each confirmed. The status write drives the customer's
/// tracking and notifications center.
class AdminOrdersTab extends StatefulWidget {
  const AdminOrdersTab({super.key, required this.orders});

  final List<OrderPreviewEntity> orders;

  @override
  State<AdminOrdersTab> createState() => _AdminOrdersTabState();
}

class _AdminOrdersTabState extends State<AdminOrdersTab> {
  OrderStatus? _filter;

  @override
  Widget build(BuildContext context) {
    final localization = context.localization;
    final List<OrderPreviewEntity> visible = widget.orders
        .where(
          (OrderPreviewEntity order) =>
              _filter == null || order.orderStatus == _filter,
        )
        .toList();
    return Column(
      children: <Widget>[
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.all(16),
          child: Row(
            children: <Widget>[
              ChoiceChip(
                label: Text(localization.admin_all_statuses),
                selected: _filter == null,
                onSelected: (_) => setState(() => _filter = null),
              ),
              for (final OrderStatus status in OrderStatus.values) ...<Widget>[
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text(adminStatusLabel(context, status)),
                  selected: _filter == status,
                  onSelected: (_) => setState(() => _filter = status),
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: visible.isEmpty
              ? Center(child: Text(localization.admin_empty_orders))
              : ListView.builder(
                  itemCount: visible.length,
                  itemBuilder: (BuildContext context, int index) {
                    final OrderPreviewEntity order = visible[index];
                    return ListTile(
                      leading: Icon(
                        Icons.receipt_long,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      title: Text(
                        '${localization.order_number} ${order.orderId}',
                      ),
                      subtitle: Text(
                        '${adminStatusLabel(context, order.orderStatus)} • '
                        '${order.date.toIso8601String().split('T').first} • '
                        '${adminNumText(order.totalPrice)} ${localization.egp} • '
                        '${localization.admin_cash_on_delivery}',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _showDetails(context, order),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Future<void> _showDetails(
    BuildContext context,
    OrderPreviewEntity order,
  ) async {
    final localization = context.localization;
    final List<OrderStatus> next = adminNextStatuses(order.orderStatus);
    final OrderStatus? chosen = await showDialog<OrderStatus>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text('${localization.order_number} ${order.orderId}'),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '${adminStatusLabel(dialogContext, order.orderStatus)} • '
                  '${order.date.toIso8601String().split('T').first}',
                ),
                const SizedBox(height: 12),
                Text(
                  localization.order_items,
                  style: Theme.of(dialogContext).textTheme.titleSmall,
                ),
                for (final OrderProductModel item in order.orderProducts)
                  Text(
                    '${item.nameFor(isArabic: isArabicLocale(context))} x${item.quantity} — '
                    '${adminNumText(item.price * item.quantity)} '
                    '${localization.egp}',
                  ),
                const SizedBox(height: 12),
                if (order.shippingAddress != null) ...<Widget>[
                  Text(
                    localization.address,
                    style: Theme.of(dialogContext).textTheme.titleSmall,
                  ),
                  Text(order.shippingAddress!.name ?? ''),
                  Text(order.shippingAddress!.summary),
                  Text(order.shippingAddress!.phone ?? ''),
                  const SizedBox(height: 12),
                ],
                if (order.deliveryZoneId != null) ...<Widget>[
                  Text(
                    '${Localizations.localeOf(context).languageCode == 'ar' ? 'منطقة التوصيل' : 'Delivery zone'}: '
                    '${order.deliveryZoneNameFor(isArabic: isArabicLocale(context)) ?? order.deliveryZoneId} • '
                    '${adminNumText(order.deliveryFee)} ${localization.egp}',
                  ),
                  const SizedBox(height: 4),
                ],
                if (order.isGift) ...<Widget>[
                  Text(
                    '${localization.gift_order}: '
                    '${order.giftRecipientName ?? ''}'
                    '${order.giftWrapping ? ' • ${Localizations.localeOf(context).languageCode == 'ar' ? 'تغليف هدايا' : 'Gift wrapping'} ${adminNumText(order.giftWrappingFee)} ${localization.egp}' : ''}',
                  ),
                  if (order.giftMessage?.trim().isNotEmpty == true)
                    Text(order.giftMessage!.trim()),
                  const SizedBox(height: 4),
                ],
                Text(
                  '${localization.total}: '
                  '${adminNumText(order.totalPrice)} ${localization.egp} '
                  '(${localization.admin_cash_on_delivery})',
                ),
                if (next.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 16),
                  Text(
                    localization.admin_order_status_change,
                    style: Theme.of(dialogContext).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  ScrollableChoiceRow(
                    spacing: 8,
                    children: <Widget>[
                      for (final OrderStatus status in next)
                        FilledButton.tonal(
                          onPressed: () =>
                              Navigator.of(dialogContext).pop(status),
                          child: Text(adminStatusLabel(dialogContext, status)),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(localization.cancel),
          ),
        ],
      ),
    );
    if (chosen == null || !context.mounted) return;
    final bool confirmed = await showAdminConfirm(
      context,
      title: localization.admin_order_status_change,
      message:
          '${adminStatusLabel(context, order.orderStatus)} → '
          '${adminStatusLabel(context, chosen)}\n'
          '${localization.admin_order_status_confirm}',
    );
    if (!confirmed || !context.mounted) return;
    await context.read<AdminCubit>().updateOrderStatus(
      orderId: order.orderId,
      next: chosen,
    );
  }
}
