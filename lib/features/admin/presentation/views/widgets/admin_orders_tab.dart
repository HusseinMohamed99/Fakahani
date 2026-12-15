import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/widgets/product_labels.dart' show isArabicLocale;
import 'package:fakahani/core/widgets/scrollable_choice_row.dart';
import 'package:fakahani/features/admin/domain/dashboard_stats.dart';
import 'package:fakahani/features/admin/presentation/logic/admin_cubit.dart';
import 'package:fakahani/features/admin/presentation/views/widgets/admin_form_widgets.dart';
import 'package:fakahani/features/checkout/data/model/order_product_model.dart';
import 'package:fakahani/features/checkout/domain/entities/courier_info.dart';
import 'package:fakahani/features/checkout/domain/entities/order_preview_entity.dart';
import 'package:fakahani/features/checkout/domain/entities/order_status.dart';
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
  AdminOrderFilter _filter = const AdminOrderFilter();

  @override
  Widget build(BuildContext context) {
    final localization = context.localization;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final List<OrderPreviewEntity> visible = _filter.apply(
      widget.orders,
      now: DateTime.now(),
    );
    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: TextField(
            onChanged: (value) => setState(
              () => _filter = AdminOrderFilter(
                status: _filter.status,
                query: value,
                needsCourierOnly: _filter.needsCourierOnly,
                todayOnly: _filter.todayOnly,
              ),
            ),
            decoration: InputDecoration(
              hintText: isArabic
                  ? 'دور برقم الطلب أو العميل أو الموبايل أو المنتج'
                  : 'Search order, customer, phone or product',
              prefixIcon: const Icon(Icons.search),
              border: const OutlineInputBorder(),
              isDense: true,
            ),
          ),
        ),
        // One summary row; every filter group lives in the
        // bottom sheet behind it (never stacked chip rows).
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  _filterSummary(isArabic),
                  style: Theme.of(context).textTheme.bodyMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              FilledButton.tonalIcon(
                onPressed: _openFilterSheet,
                icon: const Icon(Icons.tune),
                label: Text(isArabic ? 'الفلاتر' : 'Filters'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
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
                      subtitle: Text(() {
                        final courier = order.courier.isAssigned
                            ? (order.courier.name ?? '')
                            : (isArabic ? 'من غير مندوب' : 'No courier');
                        final date = order.date
                            .toIso8601String()
                            .split('T')
                            .first;
                        final status = adminStatusLabel(
                          context,
                          order.orderStatus,
                        );
                        return '$status • $date • '
                            '${adminNumText(order.totalPrice)} '
                            '${localization.egp} • $courier';
                      }()),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _showDetails(context, order),
                    );
                  },
                ),
        ),
      ],
    );
  }

  String _filterSummary(bool isArabic) {
    final parts = <String>[
      if (_filter.status != null)
        adminStatusLabel(context, _filter.status!)
      else
        isArabic ? 'كل الحالات' : 'All statuses',
      if (_filter.todayOnly) isArabic ? 'النهاردة' : 'Today',
      if (_filter.needsCourierOnly) isArabic ? 'محتاجة مندوب' : 'Needs courier',
    ];
    return parts.join(' · ');
  }

  Future<void> _openFilterSheet() async {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    var status = _filter.status;
    var needsCourier = _filter.needsCourierOnly;
    var todayOnly = _filter.todayOnly;
    final applied = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isArabic ? 'فلاتر الطلبات' : 'Order filters',
                  style: Theme.of(sheetContext).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                Text(
                  isArabic ? 'الحالة' : 'Status',
                  style: Theme.of(sheetContext).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ChoiceChip(
                        label: Text(isArabic ? 'الكل' : 'All'),
                        selected: status == null,
                        onSelected: (_) => setSheetState(() => status = null),
                      ),
                      for (final value in OrderStatus.values) ...[
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: Text(adminStatusLabel(sheetContext, value)),
                          selected: status == value,
                          onSelected: (_) =>
                              setSheetState(() => status = value),
                        ),
                      ],
                    ],
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    isArabic ? 'طلبات النهاردة بس' : "Today's orders only",
                  ),
                  value: todayOnly,
                  onChanged: (value) => setSheetState(() => todayOnly = value),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    isArabic
                        ? 'محتاجة تعيين مندوب'
                        : 'Needs courier assignment',
                  ),
                  value: needsCourier,
                  onChanged: (value) =>
                      setSheetState(() => needsCourier = value),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          status = null;
                          needsCourier = false;
                          todayOnly = false;
                          Navigator.of(sheetContext).pop(true);
                        },
                        child: Text(isArabic ? 'تصفير' : 'Reset'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: () => Navigator.of(sheetContext).pop(true),
                        child: Text(isArabic ? 'تطبيق' : 'Apply'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (applied != true || !mounted) return;
    setState(
      () => _filter = AdminOrderFilter(
        status: status,
        query: _filter.query,
        needsCourierOnly: needsCourier,
        todayOnly: todayOnly,
      ),
    );
  }

  Future<void> _showDetails(
    BuildContext context,
    OrderPreviewEntity order,
  ) async {
    final localization = context.localization;
    final List<OrderStatus> next = adminNextStatuses(order.orderStatus);
    final Object? chosen = await showDialog<Object>(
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
                    '${item.nameFor(isArabic: isArabicLocale(context))} '
                    'x${item.quantity} — '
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
                  Text(() {
                    final isAr =
                        Localizations.localeOf(context).languageCode == 'ar';
                    final label = isAr ? 'منطقة التوصيل' : 'Delivery zone';
                    final zoneName =
                        order.deliveryZoneNameFor(isArabic: isAr) ??
                        order.deliveryZoneId;
                    return '$label: $zoneName • '
                        '${adminNumText(order.deliveryFee)} '
                        '${localization.egp}';
                  }()),
                  const SizedBox(height: 4),
                ],
                if (order.isGift) ...<Widget>[
                  Text(() {
                    final isAr =
                        Localizations.localeOf(context).languageCode == 'ar';
                    final wrapLabel = isAr ? 'تغليف هدايا' : 'Gift wrapping';
                    final wrapText = order.giftWrapping
                        ? ' • $wrapLabel '
                              '${adminNumText(order.giftWrappingFee)} '
                              '${localization.egp}'
                        : '';
                    return '${localization.gift_order}: '
                        '${order.giftRecipientName ?? ''}$wrapText';
                  }()),
                  if (order.giftMessage?.trim().isNotEmpty == true)
                    Text(order.giftMessage!.trim()),
                  const SizedBox(height: 4),
                ],
                const SizedBox(height: 12),
                Text(
                  Localizations.localeOf(context).languageCode == 'ar'
                      ? 'المندوب والتتبع'
                      : 'Courier & tracking',
                  style: Theme.of(dialogContext).textTheme.titleSmall,
                ),
                Text(() {
                  final isAr = isArabicLocale(context);
                  final statusLabel = order.courier.status.labelFor(
                    isArabic: isAr,
                  );
                  if (!order.courier.isAssigned) return statusLabel;
                  final eta = order.courier.etaAt;
                  final etaText = eta == null
                      ? ''
                      : ' · ETA ${eta.hour.toString().padLeft(2, '0')}:'
                            '${eta.minute.toString().padLeft(2, '0')}';
                  return '${order.courier.name ?? ''} · '
                      '${order.courier.phone ?? ''} · '
                      '$statusLabel$etaText';
                }()),
                const SizedBox(height: 8),
                FilledButton.tonalIcon(
                  onPressed: () => Navigator.of(dialogContext).pop('courier'),
                  icon: const Icon(Icons.delivery_dining_outlined),
                  label: Text(
                    Localizations.localeOf(context).languageCode == 'ar'
                        ? 'عيّن / حدّث المندوب'
                        : 'Assign / update courier',
                  ),
                ),
                const SizedBox(height: 12),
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
    if (chosen == 'courier') {
      await _editCourier(context, order);
      return;
    }
    if (chosen is! OrderStatus) return;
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

  /// Courier assignment editor: name, phone, delivery-leg
  /// status (one scrollable row) and ETA in minutes from now.
  Future<void> _editCourier(
    BuildContext context,
    OrderPreviewEntity order,
  ) async {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final nameController = TextEditingController(
      text: order.courier.name ?? '',
    );
    final phoneController = TextEditingController(
      text: order.courier.phone ?? '',
    );
    final etaController = TextEditingController();
    var status = order.courier.status;
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) => SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              20,
              20,
              20 + MediaQuery.of(sheetContext).viewInsets.bottom,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isArabic
                        ? 'المندوب والتتبع الحي'
                        : 'Courier & live tracking',
                    style: Theme.of(sheetContext).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  adminField(
                    nameController,
                    isArabic ? 'اسم المندوب' : 'Courier name',
                  ),
                  adminField(
                    phoneController,
                    isArabic ? 'موبايل المندوب' : 'Courier phone',
                    keyboardType: TextInputType.phone,
                  ),
                  Text(
                    isArabic ? 'حالة التوصيل' : 'Delivery status',
                    style: Theme.of(sheetContext).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final value in CourierStatus.values) ...[
                          ChoiceChip(
                            label: Text(value.labelFor(isArabic: isArabic)),
                            selected: status == value,
                            onSelected: (_) =>
                                setSheetState(() => status = value),
                          ),
                          const SizedBox(width: 8),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  adminField(
                    etaController,
                    isArabic
                        ? 'الوصول المتوقع بعد كام دقيقة؟ (اختياري)'
                        : 'ETA in minutes from now (optional)',
                    keyboardType: TextInputType.number,
                  ),
                  FilledButton(
                    onPressed: () => Navigator.of(sheetContext).pop(true),
                    child: Text(isArabic ? 'حفظ' : 'Save'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (saved != true || !context.mounted) return;
    final etaMinutes = int.tryParse(etaController.text.trim());
    await context.read<AdminCubit>().updateCourier(
      orderId: order.orderId,
      courier: CourierInfo(
        name: nameController.text.trim().isEmpty
            ? null
            : nameController.text.trim(),
        phone: phoneController.text.trim().isEmpty
            ? null
            : phoneController.text.trim(),
        status: status,
        etaAt: etaMinutes == null
            ? order.courier.etaAt
            : DateTime.now().add(Duration(minutes: etaMinutes)),
      ),
    );
  }
}
