import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/navigation_extension.dart';
import 'package:fakahani/core/logic/product_filter/product_filter.dart';
import 'package:fakahani/core/logic/products_cubit/products_cubit.dart';
import 'package:fakahani/core/logic/products_cubit/products_state.dart';
import 'package:fakahani/core/routing/routes.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/widgets/app_state_view.dart';
import 'package:fakahani/core/widgets/product_grid_skeleton.dart';
import 'package:fakahani/core/widgets/products_grid_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Wishlist grid with the identity cards (cart counter
/// included) and shimmer/empty/error/offline states.
class MyWishlistViewBody extends StatelessWidget {
  const MyWishlistViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    final localization = context.localization;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.pageHorizontal,
        vertical: AppSpacing.md,
      ),
      child: CustomScrollView(
        slivers: [
          BlocBuilder<ProductsCubit, ProductsState>(
            builder: (context, state) {
              if (state is ProductsSuccess) {
                if (state.products.isEmpty) {
                  return SliverToBoxAdapter(
                    child: AppStateView.empty(
                      icon: Icons.favorite_border,
                      title: localization.favorites,
                      message: localization.no_products_yet,
                      actionLabel: localization.shop_now,
                      onAction: () =>
                          context.pushNamed(Routes.bestSellingView),
                    ),
                  );
                }
                return ProductsGridView(
                  products: state.products,
                  isFavorite: true,
                );
              }
              if (state is ProductsError) {
                final offline = looksLikeOfflineError(state.message);
                return SliverToBoxAdapter(
                  child: offline
                      ? AppStateView.offline(
                          title: localization.something_went_wrong,
                          message: localization
                              .network_request_failed_message,
                          actionLabel: localization.retry,
                          onAction: () => context
                              .read<ProductsCubit>()
                              .fetchWishlist(),
                        )
                      : AppStateView.error(
                          title: localization.something_went_wrong,
                          message: localization.general_error,
                          actionLabel: localization.retry,
                          onAction: () => context
                              .read<ProductsCubit>()
                              .fetchWishlist(),
                        ),
                );
              }
              return const ProductGridSkeleton.sliver();
            },
          ),
        ],
      ),
    );
  }
}
