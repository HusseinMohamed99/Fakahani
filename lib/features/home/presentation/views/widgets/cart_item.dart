import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/logic/product_filter/product_filter.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/theming/app_text_styles.dart';
import 'package:fakahani/core/widgets/custom_cached_network_image.dart';
import 'package:fakahani/core/widgets/product_labels.dart';
import 'package:fakahani/features/home/domain/entities/cart_item_entity.dart';
import 'package:fakahani/features/home/presentation/logic/cart_cubit/cart_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// One cart row: real photo (cached + shimmer), unit price,
/// quantity counter synced to [CartCubit] (the same cubit the
/// wishlist/home counters read), line total, and remove.
class CartItem extends StatelessWidget {
  const CartItem({super.key, required this.cartItemEntity});

  final CartItemEntity cartItemEntity;

  @override
  Widget build(BuildContext context) {
    final localization = context.localization;
    final colors = context.colors;
    final product = cartItemEntity.productEntity;
    final cubit = context.read<CartCubit>();
    // Read this exact line's live quantity (ripeness/unit
    // variants are separate rows).
    final quantity = cubit.getLineQuantity(cartItemEntity);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomCachedNetworkImageWidget(
            imageURL: product.imageURL,
            width: 72,
            height: 72,
          ),
          Gaps.w12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        product.nameFor(isArabic: isArabicLocale(context)),
                        style: context.textStyles.titleMedium,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      color: colors.error,
                      tooltip: localization.remove_from_cart,
                      onPressed: () => cubit.removeCartItem(cartItemEntity),
                    ),
                  ],
                ),
                Text(
                  '${formatPriceValue(cartItemEntity.effectiveUnitPrice)} '
                  '${localization.egp} '
                  '${perUnitLabel(context, cartItemEntity.effectiveUnit)}'
                  ' · ${ripenessLabel(context, cartItemEntity.ripeness)}',
                  style: context.textStyles.bodySmall.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                Gaps.h8,
                Row(
                  children: [
                    _CounterButton(
                      icon: Icons.remove,
                      label: localization.decrease_quantity,
                      onPressed: () => cubit.decreaseQuantity(cartItemEntity),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                      ),
                      child: Text(
                        '$quantity',
                        style: context.textStyles.titleMedium,
                      ),
                    ),
                    _CounterButton(
                      icon: Icons.add,
                      label: localization.increase_quantity,
                      onPressed: () => cubit.increaseQuantity(cartItemEntity),
                    ),
                    const Spacer(),
                    Text(
                      () {
                        final total = cartItemEntity.calculateTotalPrice();
                        return '${formatPriceValue(total)} ${localization.egp}';
                      }(),
                      style: context.textStyles.titleMedium.copyWith(
                        color: colors.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CounterButton extends StatelessWidget {
  const _CounterButton({
    required this.icon,
    required this.onPressed,
    required this.label,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xs),
            child: Icon(icon, size: 20, color: colors.onPrimaryContainer),
          ),
        ),
      ),
    );
  }
}
