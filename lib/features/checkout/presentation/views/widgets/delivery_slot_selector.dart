import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/theming/app_text_styles.dart';
import 'package:fakahani/core/widgets/app_section_header.dart';
import 'package:fakahani/features/checkout/domain/entities/delivery_slot.dart';
import 'package:flutter/material.dart';

/// "Today / Tomorrow" delivery-slot chips. Past today slots are
/// not offered (see [DeliverySlots.availableAt]).
class DeliverySlotSelector extends StatelessWidget {
  const DeliverySlotSelector({
    super.key,
    required this.selected,
    required this.onSelected,
    this.now,
  });

  final DeliverySlot selected;
  final ValueChanged<DeliverySlot> onSelected;

  /// Injectable clock for tests.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final localization = context.localization;
    final available = DeliverySlots.availableAt(now ?? DateTime.now());
    final today = available.where((slot) => slot.isToday).toList();
    final tomorrow = available.where((slot) => !slot.isToday).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSectionHeader(title: localization.delivery_time),
        if (today.isNotEmpty) ...[
          Gaps.h12,
          _dayLabel(context, localization.today),
          Gaps.h8,
          _chips(context, today),
        ],
        if (tomorrow.isNotEmpty) ...[
          Gaps.h16,
          _dayLabel(context, localization.tomorrow),
          Gaps.h8,
          _chips(context, tomorrow),
        ],
      ],
    );
  }

  Widget _dayLabel(BuildContext context, String label) {
    return Text(
      label,
      style: context.textStyles.labelLarge.copyWith(
        color: context.colors.onSurfaceVariant,
      ),
    );
  }

  Widget _chips(BuildContext context, List<DeliverySlot> slots) {
    final colors = context.colors;
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        for (final slot in slots)
          ChoiceChip(
            label: Text(slot.rangeLabel),
            selected: slot == selected,
            onSelected: (_) => onSelected(slot),
            selectedColor: colors.primary,
            backgroundColor: colors.surface,
            side: BorderSide(
              color: slot == selected ? colors.primary : colors.border,
            ),
            labelStyle: context.textStyles.labelLarge.copyWith(
              color: slot == selected
                  ? colors.onPrimary
                  : colors.onSurface,
            ),
            showCheckmark: false,
          ),
      ],
    );
  }
}

/// Localized one-line label for a slot, e.g. "Today · 9:00 – 12:00".
String deliverySlotLabel(BuildContext context, DeliverySlot slot) {
  final localization = context.localization;
  final day = slot.isToday ? localization.today : localization.tomorrow;
  return '$day · ${slot.rangeLabel}';
}
