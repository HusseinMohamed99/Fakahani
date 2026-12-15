import 'dart:async';

import 'package:fakahani/core/di/dependency_injection.dart';
import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/navigation_extension.dart';
import 'package:fakahani/core/helpers/extensions/snack_bar_extension.dart';
import 'package:fakahani/core/repos/products_repo/products_repo.dart';
import 'package:fakahani/core/routing/routes.dart';
import 'package:fakahani/core/widgets/app_button.dart';
import 'package:fakahani/features/checkout/domain/entities/checkout_rewards.dart';
import 'package:fakahani/features/checkout/domain/entities/order_preview_entity.dart';
import 'package:fakahani/features/home/domain/repos/cart_repo.dart';
import 'package:flutter/material.dart';

/// One-tap reorder, shared by the orders list and order
/// details: confirms, merges the order's snapshot items into
/// the current cart (quantities add up), reports any skipped
/// lines, then offers going to the cart.
class ReorderButton extends StatefulWidget {
  const ReorderButton({super.key, required this.order, this.compact = false});

  final OrderPreviewEntity order;

  /// Compact text-button form for the orders list card.
  final bool compact;

  @override
  State<ReorderButton> createState() => _ReorderButtonState();
}

class _ReorderButtonState extends State<ReorderButton> {
  bool _busy = false;

  Future<void> _reorder() async {
    final localization = context.localization;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(localization.reorder),
        content: Text(localization.reorder_confirmation),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(localization.cancel),
          ),
          TextButton(
            key: const ValueKey('reorder-confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(localization.reorder),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    try {
      final repo = getIt<CartRepo>();
      final current = await repo.getCart();
      // Buy-again checks the live catalogue: stock caps and
      // unavailable products are reported by name instead of
      // silently re-adding a stale snapshot.
      final catalogResult = await getIt<ProductsRepo>().getProducts();
      final catalog = catalogResult.fold((_) => null, (products) => products);
      if (catalog == null) {
        if (mounted) context.showSnackBar(localization.reorder_failed);
        return;
      }
      if (!mounted) return;
      final isArabic = Localizations.localeOf(context).languageCode == 'ar';
      final result = mergeBuyAgain(
        current: current,
        orderProducts: widget.order.orderProducts,
        catalog: catalog,
        isArabic: isArabic,
      );
      final unavailable = result.unavailableNames.isEmpty
          ? ''
          : ' • ${isArabic ? 'غير متاح' : 'Unavailable'}: '
                '${result.unavailableNames.join('، ')}';
      final capped = result.cappedNames.isEmpty
          ? ''
          : ' • ${isArabic ? 'كمية محدودة بالمخزون' : 'Stock-capped'}: '
                '${result.cappedNames.join('، ')}';
      if (result.addedItems == 0) {
        if (mounted) {
          context.showSnackBar(
            '${localization.reorder_nothing_added}$unavailable',
          );
        }
        return;
      }
      await repo.saveCart(result.cart);
      if (!mounted) return;
      final skipped = '$unavailable$capped';
      context.showSnackBar(
        '${localization.reorder_added}: '
        '${result.addedQuantity}$skipped',
      );
      final goCart = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(localization.reorder_added),
          content: Text(
            '${localization.reorder_added}: '
            '${result.addedQuantity}$skipped',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(localization.stay_here),
            ),
            TextButton(
              key: const ValueKey('reorder-go-cart'),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(localization.go_to_cart),
            ),
          ],
        ),
      );
      if (goCart == true && mounted) {
        unawaited(context.pushNamed(Routes.cartView));
      }
    } catch (_) {
      if (mounted) {
        context.showSnackBar(localization.reorder_failed);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final label = context.localization.reorder;
    if (widget.compact) {
      return TextButton.icon(
        key: ValueKey('reorder-${widget.order.orderId}'),
        onPressed: _busy ? null : _reorder,
        icon: const Icon(Icons.replay_outlined, size: 18),
        label: Text(label),
      );
    }
    return AppButton.outlined(
      key: ValueKey('reorder-${widget.order.orderId}'),
      label: label,
      icon: Icons.replay_outlined,
      isLoading: _busy,
      onPressed: _reorder,
    );
  }
}
