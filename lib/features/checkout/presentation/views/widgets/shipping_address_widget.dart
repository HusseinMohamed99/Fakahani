import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/theming/app_text_styles.dart';
import 'package:fakahani/features/checkout/domain/entities/order_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Delivery-address card on the summary step, with an edit
/// action back to the address step.
class ShippingAddressWidget extends StatelessWidget {
  const ShippingAddressWidget({super.key, required this.pageController});

  final PageController pageController;

  @override
  Widget build(BuildContext context) {
    final localization = context.localization;
    final colors = context.colors;
    final address = context.read<OrderEntity>().shippingAddressEntity;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.location_on_outlined, color: colors.primary),
          Gaps.w12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  localization.delivery_address,
                  style: context.textStyles.titleMedium,
                ),
                Gaps.h4,
                Text(
                  [
                    if ((address.name ?? '').isNotEmpty) address.name!,
                    address.summary,
                    if ((address.phone ?? '').isNotEmpty) address.phone!,
                  ].where((part) => part.isNotEmpty).join('\n'),
                  style: context.textStyles.bodyMedium.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          TextButton.icon(
            onPressed: () {
              pageController.animateToPage(
                1,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeIn,
              );
            },
            icon: const Icon(Icons.edit_outlined, size: 18),
            label: Text(localization.edit),
          ),
        ],
      ),
    );
  }
}
