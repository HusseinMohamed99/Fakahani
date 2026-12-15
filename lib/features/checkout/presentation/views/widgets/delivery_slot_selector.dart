import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/theming/app_text_styles.dart';
import 'package:fakahani/core/widgets/app_section_header.dart';
import 'package:fakahani/core/widgets/scrollable_choice_row.dart';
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
    this.allowedSlotIds = const <String>[],
  });

  final DeliverySlot selected;
  final ValueChanged<DeliverySlot> onSelected;

  /// Stage 4 delivery-zone constraint: when non-empty, only
  /// these slot ids are offered. Empty = every slot.
  final List<String> allowedSlotIds;

  /// Injectable clock for tests.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final localization = context.localization;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final allAvailable = DeliverySlots.availableAt(now ?? DateTime.now());
    final available = allowedSlotIds.isEmpty
        ? allAvailable
        : allAvailable
              .where((slot) => allowedSlotIds.contains(slot.id))
              .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSectionHeader(title: localization.delivery_time),
        Gaps.h12,
        if (available.isEmpty)
          Text(
            isArabic
                ? 'مفيش مواعيد توصيل متاحة لمنطقتك دلوقتي، جرّب منطقة تانية أو '
                      'التوصيل العادي.'
                : 'No delivery times are available for your zone '
                      'right now. Try another zone or standard delivery.',
            style: context.textStyles.bodyMedium.copyWith(
              color: context.colors.error,
              fontWeight: FontWeight.w700,
            ),
          )
        else
          _chips(context, available),
      ],
    );
  }

  Widget _chips(BuildContext context, List<DeliverySlot> slots) {
    final colors = context.colors;
    return ScrollableChoiceRow(
      spacing: AppSpacing.xs,

      children: [
        for (final slot in slots)
          ChoiceChip(
            key: ValueKey(slot.id),
            label: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  slot.isToday
                      ? context.localization.today
                      : context.localization.tomorrow,
                ),
                Text(slot.rangeLabel, textDirection: TextDirection.ltr),
              ],
            ),
            selected: slot == selected,
            onSelected: (_) => onSelected(slot),
            selectedColor: colors.primary,
            backgroundColor: colors.surface,
            side: BorderSide(
              color: slot == selected ? colors.primary : colors.border,
            ),
            labelStyle: context.textStyles.labelLarge.copyWith(
              color: slot == selected ? colors.onPrimary : colors.onSurface,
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
  return '$day · \u2066${slot.rangeLabel}\u2069';
}
