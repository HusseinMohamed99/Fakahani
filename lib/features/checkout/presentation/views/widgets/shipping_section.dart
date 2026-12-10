import 'package:fakahani/core/di/dependency_injection.dart';
import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/networking/firebase/database_service.dart';
import 'package:fakahani/features/checkout/data/checkout_sync_store.dart';
import 'package:fakahani/core/logic/product_filter/product_filter.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/theming/app_text_styles.dart';
import 'package:fakahani/core/widgets/app_section_header.dart';
import 'package:fakahani/features/checkout/data/checkout_local_store.dart';
import 'package:fakahani/features/checkout/domain/entities/delivery_slot.dart';
import 'package:fakahani/features/checkout/domain/entities/order_entity.dart';
import 'package:fakahani/features/checkout/presentation/views/widgets/delivery_slot_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Step 1: cash on delivery (the only payment method) plus the
/// delivery time slot. The slot is stored on the order and
/// persisted locally as the last selection.
class ShippingSection extends StatefulWidget {
  const ShippingSection({super.key});

  @override
  State<ShippingSection> createState() => _ShippingSectionState();
}

class _ShippingSectionState extends State<ShippingSection>
    with AutomaticKeepAliveClientMixin {
  late DeliverySlot _selectedSlot;

  @override
  void initState() {
    super.initState();
    final order = context.read<OrderEntity>();
    _selectedSlot = order.deliverySlot ?? DeliverySlotStore().restore();
    order.deliverySlot = _selectedSlot;
    order.payWithCash = true;
  }

  void _onSlotSelected(DeliverySlot slot) {
    setState(() => _selectedSlot = slot);
    context.read<OrderEntity>().deliverySlot = slot;
    DeliverySlotStore().save(slot);
    // Mirror the slot preference (with addresses) to the
    // user document; local copy stays the offline fallback.
    if (getIt.isRegistered<DatabaseServices>()) {
      final addresses = SavedAddressesStore();
      CheckoutSyncStore(getIt<DatabaseServices>()).push(
        CheckoutPrefs(
          addresses: addresses.load(),
          selectedAddressId: addresses.selectedId,
          deliverySlotId: slot.id,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final localization = context.localization;
    final colors = context.colors;
    final order = context.read<OrderEntity>();
    return ListView(
      children: [
        AppSectionHeader(title: localization.payment_method),
        Gaps.h12,
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: colors.primary, width: 2),
          ),
          child: Row(
            children: [
              Icon(Icons.payments_outlined, color: colors.primary),
              Gaps.w12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      localization.cash_on_delivery,
                      style: context.textStyles.titleMedium,
                    ),
                    Text(
                      localization.cash_on_delivery_message,
                      style: context.textStyles.bodySmall.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${formatPriceValue(order.cartEntity.totalWithDelivery)} '
                '${localization.egp}',
                style: context.textStyles.titleMedium.copyWith(
                  color: colors.primary,
                ),
              ),
            ],
          ),
        ),
        Gaps.h24,
        DeliverySlotSelector(
          selected: _selectedSlot,
          onSelected: _onSlotSelected,
        ),
      ],
    );
  }

  @override
  bool get wantKeepAlive => true;
}
