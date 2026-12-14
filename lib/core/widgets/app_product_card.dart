import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/theming/app_text_styles.dart';
import 'package:fakahani/core/widgets/custom_cached_network_image.dart';
import 'package:flutter/material.dart';

/// Storefront product card matching the approved identity: clean
/// white card, real fruit photo, name, weight + rating, price, and
/// an add button that morphs into a quantity counter in place.
///
/// Presentation only — cart state stays with the feature Cubit,
/// which passes [quantity] and the callbacks.
class AppProductCard extends StatelessWidget {
  const AppProductCard({
    super.key,
    required this.name,
    required this.priceLabel,
    this.imageUrl,
    this.weightLabel,
    this.subtitleLabel,
    this.originalPriceLabel,
    this.rating,
    this.quantity = 0,
    this.isFavorite = false,
    this.isOutOfStock = false,
    this.stockLabel,
    this.badgeLabel,
    this.onTap,
    this.onAdd,
    this.onIncrement,
    this.onDecrement,
    this.onFavorite,
    this.favoriteLabel,
    this.addLabel,
    this.incrementLabel,
    this.decrementLabel,
  });

  final String name;
  final String priceLabel;
  final String? imageUrl;
  final String? weightLabel;

  /// Optional second line (harvest/origin, offer countdown).
  final String? subtitleLabel;

  /// Optional pre-offer price, shown struck through.
  final String? originalPriceLabel;
  final double? rating;
  final int quantity;
  final bool isFavorite;

  /// Known stock is 0: the add/counter control is replaced
  /// by an honest out-of-stock label.
  final bool isOutOfStock;

  /// Optional low-stock note ("Only 3 left") from real stock.
  final String? stockLabel;
  final String? badgeLabel;
  final VoidCallback? onTap;
  final VoidCallback? onAdd;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;
  final VoidCallback? onFavorite;

  /// Accessibility labels (localized by the caller).
  final String? favoriteLabel;
  final String? addLabel;
  final String? incrementLabel;
  final String? decrementLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textStyles = context.textStyles;
    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(AppRadius.xl),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  AspectRatio(
                    aspectRatio: 4 / 3,
                    // Padded clear of the favorite heart (top-end)
                    // and badge (top-start) so wide cutouts never
                    // slide under them.
                    child: Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        28,
                        20,
                        28,
                        4,
                      ),
                      child: CustomCachedNetworkImageWidget(
                        imageURL: imageUrl,
                        width: double.infinity,
                        height: double.infinity,
                      ),
                    ),
                  ),
                  if (badgeLabel != null)
                    PositionedDirectional(
                      top: AppSpacing.xs,
                      start: AppSpacing.xs,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: colors.accent,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Text(
                          badgeLabel!,
                          style: textStyles.bodySmall.copyWith(
                            color: colors.onAccent,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  if (onFavorite != null)
                    PositionedDirectional(
                      top: 0,
                      end: 0,
                      child: IconButton(
                        onPressed: onFavorite,
                        tooltip: favoriteLabel,
                        icon: Icon(
                          isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: colors.primary,
                        ),
                      ),
                    ),
                ],
              ),
              Gaps.h12,
              Text(
                name,
                style: textStyles.titleMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (weightLabel != null || rating != null) ...[
                Gaps.h4,
                Row(
                  children: [
                    if (rating != null) ...[
                      Icon(Icons.star, size: 16, color: colors.accent),
                      Gaps.w4,
                      Text(
                        rating!.toStringAsFixed(1),
                        style: textStyles.bodySmall.copyWith(
                          color: colors.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                    if (rating != null && weightLabel != null)
                      Text(
                        ' · ',
                        style: textStyles.bodySmall.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    if (weightLabel != null)
                      Flexible(
                        child: Text(
                          weightLabel!,
                          style: textStyles.bodySmall.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                ),
              ],
              if (stockLabel != null) ...[
                Gaps.h4,
                Text(
                  stockLabel!,
                  style: textStyles.bodySmall.copyWith(
                    color: colors.error,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              if (subtitleLabel != null) ...[
                Gaps.h4,
                Text(
                  subtitleLabel!,
                  style: textStyles.bodySmall.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const Spacer(),
              Gaps.h12,
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (originalPriceLabel != null)
                          Text(
                            originalPriceLabel!,
                            style: textStyles.bodySmall.copyWith(
                              color: colors.onSurfaceVariant,
                              decoration: TextDecoration.lineThrough,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        Text(
                          priceLabel,
                          style: textStyles.price.copyWith(
                            color: colors.primary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  if (isOutOfStock)
                    Text(
                      stockLabel ?? '',
                      style: textStyles.labelLarge.copyWith(
                        color: colors.error,
                        fontWeight: FontWeight.w800,
                      ),
                    )
                  else
                    _AddOrCounter(
                      quantity: quantity,
                      onAdd: onAdd,
                      onIncrement: onIncrement,
                      onDecrement: onDecrement,
                      addLabel: addLabel,
                      incrementLabel: incrementLabel,
                      decrementLabel: decrementLabel,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddOrCounter extends StatelessWidget {
  const _AddOrCounter({
    required this.quantity,
    this.onAdd,
    this.onIncrement,
    this.onDecrement,
    this.addLabel,
    this.incrementLabel,
    this.decrementLabel,
  });

  final int quantity;
  final VoidCallback? onAdd;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;
  final String? addLabel;
  final String? incrementLabel;
  final String? decrementLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      transitionBuilder: (child, animation) =>
          ScaleTransition(scale: animation, child: child),
      child: quantity <= 0
          ? Material(
              key: const ValueKey('add'),
              color: colors.primary,
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: Semantics(
                button: true,
                label: addLabel,
                child: InkWell(
                  onTap: onAdd,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xs),
                    child: Icon(Icons.add, color: colors.onPrimary, size: 22),
                  ),
                ),
              ),
            )
          : Container(
              key: const ValueKey('counter'),
              decoration: BoxDecoration(
                color: colors.primary,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _CounterButton(
                    icon: Icons.remove,
                    onTap: onDecrement,
                    color: colors.onPrimary,
                    label: decrementLabel,
                  ),
                  Text(
                    '$quantity',
                    style: context.textStyles.labelLarge.copyWith(
                      color: colors.onPrimary,
                    ),
                  ),
                  _CounterButton(
                    icon: Icons.add,
                    onTap: onIncrement,
                    color: colors.onPrimary,
                    label: incrementLabel,
                  ),
                ],
              ),
            ),
    );
  }
}

class _CounterButton extends StatelessWidget {
  const _CounterButton({
    required this.icon,
    required this.onTap,
    required this.color,
    this.label,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final Color color;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xs),
          child: Icon(icon, color: color, size: 20),
        ),
      ),
    );
  }
}
