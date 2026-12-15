import 'dart:async';

import 'package:fakahani/core/di/dependency_injection.dart';
import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/logic/product_filter/product_filter.dart';
import 'package:fakahani/core/networking/firebase/database_service.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/theming/app_text_styles.dart';
import 'package:fakahani/core/widgets/app_section_header.dart';
import 'package:fakahani/core/widgets/fakahani_icons.dart';
import 'package:fakahani/core/widgets/product_labels.dart' show isArabicLocale;
import 'package:fakahani/core/widgets/scrollable_choice_row.dart';
import 'package:fakahani/features/checkout/data/checkout_local_store.dart';
import 'package:fakahani/features/checkout/data/checkout_sync_store.dart';
import 'package:fakahani/features/checkout/domain/entities/delivery_slot.dart';
import 'package:fakahani/features/checkout/domain/entities/delivery_zone.dart';
import 'package:fakahani/features/checkout/domain/entities/order_entity.dart';
import 'package:fakahani/features/checkout/presentation/views/widgets/delivery_slot_selector.dart';
import 'package:fakahani/features/storefront/data/storefront_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Step 1: cash on delivery (the only payment method), the
/// delivery zone picker (Stage 4, one horizontally scrollable
/// row; no zone = the standard delivery rule) and the
/// delivery time slot, constrained by the chosen zone's
/// slots when it defines any. The slot is stored on the
/// order and persisted locally as the last selection.
class ShippingSection extends StatefulWidget {
  const ShippingSection({super.key});

  @override
  State<ShippingSection> createState() => _ShippingSectionState();
}

class _ShippingSectionState extends State<ShippingSection>
    with AutomaticKeepAliveClientMixin {
  late DeliverySlot _selectedSlot;
  List<DeliveryZone> _zones = const <DeliveryZone>[];
  bool _zonesLoaded = false;

  @override
  void initState() {
    super.initState();
    final order = context.read<OrderEntity>();
    _selectedSlot = order.deliverySlot ?? DeliverySlotStore().restore();
    order.deliverySlot = _selectedSlot;
    order.payWithCash = true;
    unawaited(_loadZones());
  }

  Future<void> _loadZones() async {
    // No DI/database (bare tests) or no active zones: the
    // picker simply does not appear and the standard rule
    // applies — never an invented zone.
    List<DeliveryZone> zones = const <DeliveryZone>[];
    if (getIt.isRegistered<StorefrontStore>()) {
      zones = await getIt<StorefrontStore>().loadZones();
    } else if (getIt.isRegistered<DatabaseServices>()) {
      zones = await StorefrontStore(getIt<DatabaseServices>()).loadZones();
    }
    if (!mounted) return;
    setState(() {
      _zones = zones;
      _zonesLoaded = true;
    });
  }

  void _onZoneSelected(DeliveryZone? zone) {
    final order = context.read<OrderEntity>();
    setState(() => order.deliveryZone = zone);
    // Constrain the slot to the zone: keep the current one
    // when allowed, otherwise move to the first bookable
    // zone slot. When none is bookable, the selector shows
    // the honest empty message and placing the order is
    // blocked until another zone/standard is chosen.
    if (zone != null && !zone.allowsSlot(_selectedSlot.id)) {
      final allowed = zone.filterSlots(
        DeliverySlots.availableAt(DateTime.now()),
      );
      if (allowed.isNotEmpty) _onSlotSelected(allowed.first);
    }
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
                '${formatPriceValue(order.breakdown.total)} '
                '${localization.egp}',
                style: context.textStyles.titleMedium.copyWith(
                  color: colors.primary,
                ),
              ),
            ],
          ),
        ),
        if (_zonesLoaded && _zones.isNotEmpty) ...[
          Gaps.h24,
          _zonePicker(context, order),
        ],
        Gaps.h24,
        DeliverySlotSelector(
          selected: _selectedSlot,
          onSelected: _onSlotSelected,
          allowedSlotIds: order.deliveryZone?.slots ?? const <String>[],
        ),
      ],
    );
  }

  /// ONE horizontally scrollable row: standard delivery
  /// (no zone, existing rule) plus every active zone with
  /// its real fee. Never wraps, never a second row.
  Widget _zonePicker(BuildContext context, OrderEntity order) {
    final localization = context.localization;
    final colors = context.colors;
    final isArabic = isArabicLocale(context);
    final selected = order.deliveryZone;
    ChoiceChip chip({
      required Key key,
      required String label,
      required bool isSelected,
      required VoidCallback onSelected,
    }) {
      return ChoiceChip(
        key: key,
        avatar: FakahaniIcon(
          FakahaniIconKind.delivery,
          size: 18,
          color: isSelected ? colors.onPrimary : colors.primary,
          accentColor: colors.accent,
        ),
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => onSelected(),
        selectedColor: colors.primary,
        backgroundColor: colors.surface,
        side: BorderSide(color: isSelected ? colors.primary : colors.border),
        labelStyle: context.textStyles.labelLarge.copyWith(
          color: isSelected ? colors.onPrimary : colors.onSurface,
        ),
        showCheckmark: false,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSectionHeader(title: isArabic ? 'منطقة التوصيل' : 'Delivery zone'),
        Gaps.h12,
        ScrollableChoiceRow(
          spacing: AppSpacing.xs,
          children: [
            chip(
              key: const ValueKey('zone-standard'),
              label: isArabic ? 'التوصيل العادي' : 'Standard delivery',
              isSelected: selected == null,
              onSelected: () => _onZoneSelected(null),
            ),
            for (final zone in _zones)
              chip(
                key: ValueKey('zone-${zone.id}'),
                label: () {
                  final fee = zone.feeFor(
                    subtotal: order.subtotal,
                    hasCoupon: order.couponDiscount > 0,
                  );
                  final feeText = fee == 0 && order.subtotal > 0
                      ? localization.free_delivery
                      : '${formatPriceValue(zone.fee)} ${localization.egp}';
                  return '${zone.nameFor(isArabic: isArabic)} · $feeText';
                }(),
                isSelected: selected?.id == zone.id,
                onSelected: () => _onZoneSelected(zone),
              ),
          ],
        ),
        if (selected != null) ...[
          Gaps.h8,
          Text(
            () {
              final threshold = formatPriceValue(selected.freeThreshold);
              final name = selected.nameFor(isArabic: isArabic);
              if (selected.freeThreshold > 0) {
                return isArabic
                    ? 'التوصيل مجاني في $name من $threshold جنيه من غير كوبون.'
                    : 'Free delivery in $name from $threshold EGP '
                          'without a coupon.';
              }
              final feeText = formatPriceValue(selected.fee);
              return isArabic
                  ? 'رسوم توصيل $name: $feeText جنيه.'
                  : '$name delivery fee: $feeText EGP.';
            }(),
            style: context.textStyles.bodySmall.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }

  @override
  bool get wantKeepAlive => true;
}
