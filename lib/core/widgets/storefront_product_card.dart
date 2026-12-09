import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/logic/product_filter/product_filter.dart';
import 'package:fakahani/core/widgets/app_product_card.dart';
import 'package:flutter/material.dart';

/// [AppProductCard] bound to a real [ProductEntity]: price and
/// weight labels are formatted from the entity, and the badge
/// reflects real flags only (featured, else organic). Cart and
/// favorite state stay with the caller's Cubits.
class StorefrontProductCard extends StatelessWidget {
  const StorefrontProductCard({
    super.key,
    required this.product,
    this.quantity = 0,
    this.onTap,
    this.onAdd,
    this.onIncrement,
    this.onDecrement,
    this.onFavorite,
  });

  final ProductEntity product;
  final int quantity;
  final VoidCallback? onTap;
  final VoidCallback? onAdd;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;
  final VoidCallback? onFavorite;

  @override
  Widget build(BuildContext context) {
    final localization = context.localization;
    return AppProductCard(
      name: product.name,
      priceLabel:
          '${formatPriceValue(product.price)} ${localization.egp}',
      imageUrl: product.imageURL,
      weightLabel: '${product.uintAmount} ${localization.grams}',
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
