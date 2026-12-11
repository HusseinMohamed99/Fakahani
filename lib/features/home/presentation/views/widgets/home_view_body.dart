import 'package:fakahani/core/entities/catalog_category.dart';
import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/navigation_extension.dart';
import 'package:fakahani/core/logic/product_extras/product_extras.dart';
import 'package:fakahani/core/logic/product_filter/product_filter.dart'
    show looksLikeOfflineError;
import 'package:fakahani/core/logic/products_cubit/products_cubit.dart';
import 'package:fakahani/core/logic/products_cubit/products_state.dart';
import 'package:fakahani/core/routing/routes.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/theming/app_text_styles.dart';
import 'package:fakahani/core/widgets/app_section_header.dart';
import 'package:fakahani/core/widgets/app_state_view.dart';
import 'package:fakahani/core/widgets/product_grid_skeleton.dart';
import 'package:fakahani/core/widgets/products_grid_view.dart';
import 'package:fakahani/features/home/domain/entities/weekly_basket.dart';
import 'package:fakahani/features/home/presentation/views/widgets/category_chips_row.dart';
import 'package:fakahani/features/home/presentation/views/widgets/custom_home_app_bar.dart';
import 'package:fakahani/features/home/presentation/views/widgets/home_offers_banner.dart';
import 'package:fakahani/features/home/presentation/views/widgets/home_storefront_sections.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shimmer/shimmer.dart';

/// Home storefront: greeting, search entry, featured offers
/// banner, data-derived category chips, the best-selling
/// section (server order), and the product grid filtered by
/// the selected chip. Loading shows shimmer skeletons;
/// empty/error/offline use [AppStateView] with retry.
class HomeViewBody extends StatefulWidget {
  const HomeViewBody({super.key});

  @override
  State<HomeViewBody> createState() => _HomeViewBodyState();
}

class _HomeViewBodyState extends State<HomeViewBody> {
  String? _category;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageHorizontal,
        AppSpacing.md,
        AppSpacing.pageHorizontal,
        0,
      ),
      child: Column(
        children: [
          const CustomHomeAppBar(),
          Gaps.h16,
          const _HomeSearchEntry(),
          Gaps.h16,
          Expanded(
            child: BlocBuilder<ProductsCubit, ProductsState>(
              builder: (context, state) {
                return RefreshIndicator(
                  onRefresh: () =>
                      context.read<ProductsCubit>().getHomeProducts(),
                  child: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: _slivers(context, state),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _slivers(BuildContext context, ProductsState state) {
    final localization = context.localization;
    if (state is ProductsError) {
      final offline = looksLikeOfflineError(state.message);
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: offline
              ? AppStateView.offline(
                  title: localization.something_went_wrong,
                  message: localization.network_request_failed_message,
                  actionLabel: localization.retry,
                  onAction: () =>
                      context.read<ProductsCubit>().getHomeProducts(),
                )
              : AppStateView.error(
                  title: localization.something_went_wrong,
                  message: localization.general_error,
                  actionLabel: localization.retry,
                  onAction: () =>
                      context.read<ProductsCubit>().getHomeProducts(),
                ),
        ),
      ];
    }
    if (state is! HomeProductsSuccess) {
      return [
        const SliverToBoxAdapter(child: _BannerSkeleton()),
        SliverToBoxAdapter(
          child: Shimmer.fromColors(
            baseColor: context.colors.shimmerBase,
            highlightColor: context.colors.shimmerHighlight,
            child: Row(
              children: List.generate(
                3,
                (_) => Expanded(
                  child: Container(
                    margin: const EdgeInsets.all(6),
                    height: 38,
                    decoration: BoxDecoration(
                      color: context.colors.surface,
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),

        SliverToBoxAdapter(child: Gaps.h16),
        ProductGridSkeleton.sliver(),
        SliverToBoxAdapter(child: Gaps.h24),
      ];
    }

    final products = state.products;
    if (products.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: AppStateView.empty(
            title: localization.no_products_yet,
            message: localization.catalog_empty_message,
            actionLabel: localization.retry,
            onAction: () => context.read<ProductsCubit>().getHomeProducts(),
          ),
        ),
      ];
    }

    final language = Localizations.localeOf(context).languageCode;
    final selected = state.categories
        .where((c) => c.id == _category)
        .firstOrNull;
    final filtered = productsInCategory(products, selected?.id);
    final showBestSelling =
        selected == null && state.bestSellingProducts.isNotEmpty;
    // Phase 4 PR3 sections exist only when their data does:
    // harvest/offers hide when empty; the basket falls back
    // to a labeled composition from the real catalogue.
    final harvest = harvestProducts(products);
    final offers = seasonalOffers(products);
    final baskets = basketsToShow(
      stored: state.baskets,
      bestSelling: state.bestSellingProducts,
      products: products,
    );
    final showExtras = selected == null;

    return [
      if (showExtras) ...[
        SliverToBoxAdapter(child: HomeOffersBanner(products: products)),
        const SliverToBoxAdapter(child: Gaps.h16),
      ],
      if (state.categoriesFailed || state.categories.isEmpty)
        SliverToBoxAdapter(
          child: Row(
            children: [
              Expanded(
                child: Text(
                  state.categoriesFailed
                      ? (language == 'ar'
                            ? 'تعذّر تحميل الأقسام'
                            : 'Could not load categories')
                      : (language == 'ar'
                            ? 'لا توجد أقسام حالياً'
                            : 'No categories available'),
                ),
              ),
              TextButton(
                onPressed: () =>
                    context.read<ProductsCubit>().getHomeProducts(),
                child: Text(localization.retry),
              ),
            ],
          ),
        ),
      SliverToBoxAdapter(
        child: CategoryChipsRow(
          products: products,
          categories: state.categories,
          selected: selected?.id,
          onSelected: (category) {
            setState(() => _category = category);
          },
        ),
      ),
      const SliverToBoxAdapter(child: Gaps.h16),
      if (showExtras && harvest.isNotEmpty) ...[
        SliverToBoxAdapter(
          child: AppSectionHeader(title: localization.harvest_of_today),
        ),
        const SliverToBoxAdapter(child: Gaps.h12),
        SliverToBoxAdapter(child: HomeProductRow(products: harvest)),
        const SliverToBoxAdapter(child: Gaps.h24),
      ],
      if (showExtras && offers.isNotEmpty) ...[
        SliverToBoxAdapter(
          child: AppSectionHeader(title: localization.seasonal_offers),
        ),
        const SliverToBoxAdapter(child: Gaps.h12),
        SliverToBoxAdapter(
          child: HomeProductRow(products: offers, offersCountdown: true),
        ),
        const SliverToBoxAdapter(child: Gaps.h24),
      ],
      if (showExtras && baskets.isNotEmpty) ...[
        SliverToBoxAdapter(
          child: AppSectionHeader(
            title: localization.weekly_basket,
            actionLabel: localization.view_basket,
            onAction: () {
              context.pushNamed(Routes.weeklyBasketView);
            },
          ),
        ),
        const SliverToBoxAdapter(child: Gaps.h12),
        SliverToBoxAdapter(child: WeeklyBasketCard(basket: baskets.first)),
        const SliverToBoxAdapter(child: Gaps.h24),
      ],
      if (showBestSelling) ...[
        SliverToBoxAdapter(
          child: AppSectionHeader(
            title: localization.best_selling,
            actionLabel: localization.view_all,
            onAction: () {
              context.pushNamed(Routes.bestSellingView);
            },
          ),
        ),
        const SliverToBoxAdapter(child: Gaps.h12),
        SliverToBoxAdapter(
          child: HomeProductRow(products: state.bestSellingProducts),
        ),
        const SliverToBoxAdapter(child: Gaps.h24),
      ],
      SliverToBoxAdapter(
        child: AppSectionHeader(
          title: selected == null
              ? localization.all_products
              : selected.label(language),
        ),
      ),
      const SliverToBoxAdapter(child: Gaps.h12),
      if (filtered.isEmpty)
        SliverToBoxAdapter(
          child: AppStateView.empty(
            title: localization.no_products_found,
            message: localization.try_different_search,
          ),
        )
      else
        ProductsGridView(products: filtered),
      const SliverToBoxAdapter(child: Gaps.h24),
    ];
  }
}

/// Read-only search field look that opens the search screen,
/// where the real query/filter/sort lives.
class _HomeSearchEntry extends StatelessWidget {
  const _HomeSearchEntry();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        onTap: () => context.pushNamed(Routes.searchView),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm + 2,
          ),
          decoration: BoxDecoration(
            border: Border.all(color: colors.border),
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          child: Row(
            children: [
              Icon(Icons.search, color: colors.primary),
              Gaps.w8,
              Expanded(
                child: Text(
                  context.localization.look_for,
                  style: context.textStyles.bodyMedium.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
              Icon(Icons.tune, color: colors.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _BannerSkeleton extends StatelessWidget {
  const _BannerSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 192,
      decoration: BoxDecoration(
        color: context.colors.shimmerBase,
        borderRadius: BorderRadius.circular(AppRadius.xxl),
      ),
    );
  }
}
