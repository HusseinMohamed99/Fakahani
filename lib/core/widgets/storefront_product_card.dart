import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/logic/product_extras/product_extras.dart';
import 'package:fakahani/core/logic/product_filter/product_filter.dart';
import 'package:fakahani/core/widgets/app_product_card.dart';
import 'package:fakahani/core/widgets/product_labels.dart';
import 'package:flutter/material.dart';

/// [AppProductCard] bound to a real [ProductEntity]: price
/// (live offer price when stored, original struck through),
/// unit/weight label, harvest/origin subtitle, and the badge
/// from real flags only (featured, else organic). Cart and
/// favorite state stay with the caller's Cubits.
class StorefrontProductCard extends StatelessWidget {
  const StorefrontProductCard({
    super.key,
    required this.product,
    this.quantity = 0,
    this.subtitleOverride,
    this.onTap,
    this.onAdd,
    this.onIncrement,
    this.onDecrement,
    this.onFavorite,
  });

  final ProductEntity product;
  final int quantity;

  /// Replaces the harvest/origin subtitle (offers row passes
  /// the countdown here).
  final String? subtitleOverride;
  final VoidCallback? onTap;
  final VoidCallback? onAdd;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;
  final VoidCallback? onFavorite;

  @override
  Widget build(BuildContext context) {
    final localization = context.localization;
    final offerLive = hasActiveOffer(product) &&
        effectivePrice(product) < product.price;
    final hasUnitData = product.unit != null ||
        product.pricePerKg != null ||
        product.pricePerPiece != null;
    return AppProductCard(
      name: product.name,
      priceLabel:
          '${formatPriceValue(effectivePrice(product))} '
          '${localization.egp}',
      originalPriceLabel: offerLive
          ? '${formatPriceValue(product.price)} '
              '${localization.egp}'
          : null,
      imageUrl: product.imageURL,
      weightLabel: hasUnitData
          ? perUnitLabel(context, product.defaultUnit)
          : '${product.uintAmount} ${localization.grams}',
      subtitleLabel:
          subtitleOverride ?? harvestOriginLabel(context, product),
      rating: product.ratingCount > 0 || product.avgRating > 0
          ? product.avgRating.toDouble()
          : null,
      quantity: quantity,
      isFavorite: product.isFavorite,
      badgeLabel: product.isFeaturedItem
          ? localization.featured
          : (product.isOrganic ? localization.organic : null),
      onTap: onTap,
      onAdd: onAdd,
      onIncrement: onIncrement,
      onDecrement: onDecrement,
      onFavorite: onFavorite,
    );
  }
}
