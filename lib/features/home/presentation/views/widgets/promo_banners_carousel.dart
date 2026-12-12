import 'package:fakahani/core/entities/catalog_category.dart';
import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/entities/promo_banner.dart';
import 'package:fakahani/core/helpers/extensions/navigation_extension.dart';
import 'package:fakahani/core/helpers/extensions/snack_bar_extension.dart';
import 'package:fakahani/core/routing/routes.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/theming/app_text_styles.dart';
import 'package:fakahani/core/widgets/custom_cached_network_image.dart';
import 'package:fakahani/core/widgets/fakahani_icons.dart';
import 'package:fakahani/core/widgets/product_labels.dart' show isArabicLocale;
import 'package:fakahani/features/home/presentation/views/widgets/home_offers_banner.dart';
import 'package:flutter/material.dart';

/// Stage 4 home promo banners: only real admin banners that
/// are active and inside their display window, in admin
/// order, as one horizontally scrollable carousel. When no
/// banner is live, the existing featured-offers banner shows
/// instead — never a fake promo. Tapping navigates to the
/// banner target when it resolves (category filter on home,
/// product details, or today's deals); an unresolvable
/// target says so honestly instead of doing nothing.
class PromoBannersCarousel extends StatelessWidget {
  const PromoBannersCarousel({
    super.key,
    required this.banners,
    required this.products,
    required this.categories,
    required this.onCategorySelected,
    this.now,
  });

  final List<PromoBanner> banners;
  final List<ProductEntity> products;
  final List<CatalogCategory> categories;
  final ValueChanged<String> onCategorySelected;

  /// Injectable clock for tests.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final live = visibleBanners(banners, now ?? DateTime.now());
    if (live.isEmpty) return HomeOffersBanner(products: products);
    return SizedBox(
      height: 192,
      child: ListView.separated(
        key: const ValueKey('promo-banners-carousel'),
        scrollDirection: Axis.horizontal,
        itemCount: live.length,
        separatorBuilder: (context, index) => Gaps.w12,
        itemBuilder: (context, index) => _PromoBannerCard(
          banner: live[index],
          onTap: () => _open(context, live[index]),
        ),
      ),
    );
  }

  void _open(BuildContext context, PromoBanner banner) {
    final isArabic = isArabicLocale(context);
    switch (banner.targetType) {
      case BannerTargetType.deals:
        context.pushNamed(Routes.dailyDealsView);
      case BannerTargetType.product:
        ProductEntity? match;
        for (final product in products) {
          if (product.code == banner.targetId ||
              product.id == banner.targetId) {
            match = product;
            break;
          }
        }
        if (match == null) {
          context.showSnackBar(
            isArabic
                ? 'المنتج ده مش متاح حاليًا'
                : 'This product is not available right now',
          );
          return;
        }
        context.pushNamed(Routes.productDetailsView, arguments: match);
      case BannerTargetType.category:
        final known =
            categories.any((category) => category.id == banner.targetId) ||
            products.any((product) => product.categoryId == banner.targetId);
        if (!known) {
          context.showSnackBar(
            isArabic
                ? 'القسم ده مش متاح حاليًا'
                : 'This category is not available right now',
          );
          return;
        }
        onCategorySelected(banner.targetId);
    }
  }
}

class _PromoBannerCard extends StatelessWidget {
  const _PromoBannerCard({required this.banner, required this.onTap});

  final PromoBanner banner;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isArabic = isArabicLocale(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final width = MediaQuery.sizeOf(context).width - 64;
    return Material(
      key: ValueKey('promo-banner-${banner.id}'),
      // Magenta in light, deep plum in dark — the identity
      // panel the offers banner already uses.
      color: isDark ? const Color(0xFF4A044E) : colors.primary,
      borderRadius: BorderRadius.circular(AppRadius.xxl),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: width.clamp(260, 420).toDouble(),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.md,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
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
                          isArabic ? 'عرض خاص' : 'Special offer',
                          style: context.textStyles.bodySmall.copyWith(
                            color: colors.onAccent,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Gaps.h8,
                      Text(
                        banner.titleFor(isArabic: isArabic),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: context.textStyles.titleLarge.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Gaps.h8,
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            isArabic ? 'شوف العرض' : 'See the offer',
                            style: context.textStyles.bodyMedium.copyWith(
                              color: colors.accent,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Gaps.w4,
                          Icon(
                            isArabic
                                ? Icons.arrow_back_rounded
                                : Icons.arrow_forward_rounded,
                            size: 18,
                            color: colors.accent,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (banner.imageUrl.isNotEmpty)
                SizedBox(
                  width: 132,
                  height: double.infinity,
                  child: CustomCachedNetworkImageWidget(
                    imageURL: banner.imageUrl,
                    borderRadius: BorderRadius.zero,
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: AppSpacing.lg),
                  child: FakahaniIcon(
                    FakahaniIconKind.coupon,
                    size: 64,
                    color: Colors.white,
                    accentColor: colors.accent,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
