import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/theming/app_text_styles.dart';
import 'package:flutter/material.dart';

/// Magenta count banner at the top of the cart.
class CartHeader extends StatelessWidget {
  const CartHeader({super.key, required this.itemCount});

  final num itemCount;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Text(
        '${context.localization.you_have} $itemCount '
        '${context.localization.products_item}',
        textAlign: TextAlign.center,
        style: context.textStyles.labelLarge.copyWith(
          color: colors.onPrimaryContainer,
        ),
      ),
    );
  }
}
