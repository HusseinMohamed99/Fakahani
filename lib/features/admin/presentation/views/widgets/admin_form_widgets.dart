import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/features/admin/domain/admin_validation.dart';
import 'package:fakahani/features/checkout/domain/entities/order_status.dart';
import 'package:flutter/material.dart';

/// Shared admin form pieces: text field, confirm dialog,
/// localized validation messages and order-status labels
/// (reusing the customer-facing status strings).

Widget adminField(
  TextEditingController controller,
  String label, {
  TextInputType? keyboardType,
  bool enabled = true,
  int maxLines = 1,
}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextField(
      controller: controller,
      enabled: enabled,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    ),
  );
}

Future<bool> showAdminConfirm(
  BuildContext context, {
  required String title,
  required String message,
}) async {
  final bool? confirmed = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(dialogContext.localization.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(dialogContext.localization.admin_confirm),
        ),
      ],
    ),
  );
  return confirmed == true;
}

String adminErrorText(BuildContext context, AdminFormError error) {
  final localization = context.localization;
  return switch (error) {
    AdminFormError.nameRequired => localization.admin_err_name,
    AdminFormError.codeRequired ||
    AdminFormError.codeInvalid => localization.admin_err_code,
    AdminFormError.priceInvalid => localization.admin_err_price,
    AdminFormError.stockInvalid => localization.admin_err_stock,
    AdminFormError.imageUrlInvalid => localization.admin_err_image,
    AdminFormError.offerPriceInvalid => localization.admin_err_offer,
    AdminFormError.dateInvalid => localization.admin_err_date,
    AdminFormError.couponDiscountRequired =>
      localization.admin_err_coupon_discount,
    AdminFormError.couponPercentInvalid =>
      localization.admin_err_coupon_percent,
    AdminFormError.couponFixedInvalid ||
    AdminFormError.couponMinInvalid ||
    AdminFormError.couponCapInvalid => localization.admin_err_coupon_amount,
    AdminFormError.basketItemsRequired ||
    AdminFormError.basketItemInvalid => localization.admin_err_basket_items,
  };
}

String adminStatusLabel(BuildContext context, OrderStatus status) {
  final localization = context.localization;
  return switch (status) {
    OrderStatus.received => localization.order_status_received,
    OrderStatus.preparing => localization.order_status_preparing,
    OrderStatus.onTheWay => localization.order_status_on_the_way,
    OrderStatus.delivered => localization.order_status_delivered,
    OrderStatus.cancelled => localization.order_status_cancelled,
  };
}

/// Legal next statuses from [status], in lifecycle order.
List<OrderStatus> adminNextStatuses(OrderStatus status) {
  return OrderStatus.values
      .where((OrderStatus next) => status.canTransitionTo(next))
      .toList();
}

double? parseAdminDouble(String text) =>
    double.tryParse(text.trim().replaceAll(',', '.'));

int? parseAdminInt(String text) => int.tryParse(text.trim());

String adminNumText(num? value) {
  if (value == null) return '';
  return value == value.roundToDouble()
      ? value.toInt().toString()
      : value.toString();
}
