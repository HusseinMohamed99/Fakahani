import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/navigation_extension.dart';
import 'package:fakahani/core/logic/product_filter/product_filter.dart';
import 'package:fakahani/core/routing/routes.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/theming/app_text_styles.dart';
import 'package:fakahani/core/widgets/custom_cached_network_image.dart';
import 'package:fakahani/core/widgets/product_labels.dart' show isArabicLocale;
import 'package:flutter/material.dart';

/// Offers banner built from featured products only: real
/// photo, real price, no invented discount. Magenta panel
/// with the yellow accent badge from the identity. Tapping a
/// banner opens that product. Renders nothing when the
/// catalogue has no featured products.
class HomeOffersBanner extends StatelessWidget {
  const HomeOffersBanner({super.key, required this.products});

  final List<ProductEntity> products;

  @override
  Widget build(BuildContext context) {
    final featured = featuredProducts(products);
    if (featured.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 192,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: featured.length,
        separatorBuilder: (context, index) => Gaps.w12,
        itemBuilder: (context, index) {
          return _OfferBannerCard(product: featured[index]);
        },
      ),
    );
  }
}

class _OfferBannerCard extends StatelessWidget {
  const _OfferBannerCard({required this.product});

  final ProductEntity product;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final localization = context.localization;
    final width = MediaQuery.sizeOf(context).width - 64;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      // Dark mode: deep plum panel so the yellow price/badge
      // keep strong contrast (bright magenta washed them out).
      color: isDark ? const Color(0xFF4A044E) : colors.primary,
      borderRadius: BorderRadius.circular(AppRadius.xxl),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          context.pushNamed(Routes.productDetailsView, arguments: product);
        },
        child: SizedBox(
          width: width.clamp(260, 420).toDouble(),
          child: Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.md,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.xxs,
                        ),
                        decoration: BoxDecoration(
                          color: colors.accent,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Text(
                          localization.featured_offers,
                          style: context.textStyles.bodySmall.copyWith(
                            color: colors.onAccent,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Gaps.h8,
                      Text(
                        product.nameFor(isArabic: isArabicLocale(context)),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.textStyles.titleLarge.copyWith(
                          color: colors.onPrimary,
                        ),
                      ),
                      Gaps.h4,
                      Text(
                        '${formatPriceValue(product.price)} '
                        '${localization.egp} / ${localization.kilo}',
                        style: context.textStyles.price.copyWith(
                          color: colors.accent,
                        ),
                      ),
                      Gaps.h8,
                      Text(
                        localization.shop_now,
                        style: context.textStyles.labelLarge.copyWith(
                          color: colors.onPrimary,
                          decoration: TextDecoration.underline,
                          decorationColor: colors.accent,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(
                width: 128,
                height: double.infinity,
                child: CustomCachedNetworkImageWidget(
                  imageURL: product.imageURL,
                  width: 128,
                  height: double.infinity,
                  borderRadius: BorderRadius.zero,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
