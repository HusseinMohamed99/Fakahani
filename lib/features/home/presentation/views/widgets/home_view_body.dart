import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/navigation_extension.dart';
import 'package:fakahani/core/logic/product_filter/product_filter.dart';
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
import 'package:fakahani/core/widgets/storefront_product_card.dart';
import 'package:fakahani/features/home/presentation/logic/cart_cubit/cart_cubit.dart';
import 'package:fakahani/features/home/presentation/logic/cart_cubit/cart_state.dart';
import 'package:fakahani/features/home/presentation/views/widgets/category_chips_row.dart';
import 'package:fakahani/features/home/presentation/views/widgets/custom_home_app_bar.dart';
import 'package:fakahani/features/home/presentation/views/widgets/home_offers_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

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
  ProductCategory _category = ProductCategory.all;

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
      return const [
        SliverToBoxAdapter(child: _BannerSkeleton()),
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
            actionLabel: localization.retry,
            onAction: () =>
                context.read<ProductsCubit>().getHomeProducts(),
          ),
        ),
      ];
    }

    final filtered = applyProductFilter(
      products,
      ProductFilterCriteria(category: _category),
    );
    final showBestSelling = _category == ProductCategory.all &&
        state.bestSellingProducts.isNotEmpty;

    return [
      SliverToBoxAdapter(child: HomeOffersBanner(products: products)),
      const SliverToBoxAdapter(child: Gaps.h16),
      SliverToBoxAdapter(
        child: CategoryChipsRow(
          counts: productCategoryCounts(products),
          selected: _category,
          onSelected: (category) {
            setState(() => _category = category);
          },
        ),
      ),
      const SliverToBoxAdapter(child: Gaps.h16),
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
          child: _BestSellingRow(products: state.bestSellingProducts),
        ),
        const SliverToBoxAdapter(child: Gaps.h24),
      ],
      SliverToBoxAdapter(
        child: AppSectionHeader(
          title: _category == ProductCategory.all
              ? localization.all_products
              : productCategoryLabel(context, _category),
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

/// Horizontal best-selling cards with the same cart/favorite
/// wiring as the grid.
class _BestSellingRow extends StatelessWidget {
  const _BestSellingRow({required this.products});

  final List<ProductEntity> products;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: ProductGridLayout.mainAxisExtent,
      child: BlocBuilder<CartCubit, CartState>(
        builder: (context, cartState) {
          final cartCubit = context.read<CartCubit>();
          return ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: products.length,
            separatorBuilder: (context, index) => Gaps.w12,
            itemBuilder: (context, index) {
              final product = products[index];
              return SizedBox(
                width: 168,
                child: StorefrontProductCard(
                  product: product,
                  quantity: cartCubit.getQuantityOf(product),
                  onTap: () {
                    context.pushNamed(
                      Routes.productDetailsView,
                      arguments: product,
                    );
                  },
                  onAdd: () => cartCubit.addProduct(product),
                  onIncrement: () {
                    final item =
                        cartCubit.cartEntity.getCartItem(product);
                    if (item != null) {
                      cartCubit.increaseQuantity(item);
                    }
                  },
                  onDecrement: () {
                    final item =
                        cartCubit.cartEntity.getCartItem(product);
                    if (item != null) {
                      cartCubit.decreaseQuantity(item);
                    }
                  },
                  onFavorite: () {
                    context
                        .read<ProductsCubit>()
                        .toggleFavorite(product);
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
