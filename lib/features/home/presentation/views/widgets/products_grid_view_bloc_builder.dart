import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/logic/product_filter/product_filter.dart';
import 'package:fakahani/core/logic/products_cubit/products_cubit.dart';
import 'package:fakahani/core/logic/products_cubit/products_state.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/widgets/app_state_view.dart';
import 'package:fakahani/core/widgets/product_grid_skeleton.dart';
import 'package:fakahani/core/widgets/products_grid_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Sliver product grid driven by [ProductsCubit]: shimmer
/// skeleton while loading, identity empty/error/offline
/// states with retry, and the card grid on success.
class ProductsGridViewBlocBuilder extends StatelessWidget {
  const ProductsGridViewBlocBuilder({super.key, this.onRetry});

  /// Defaults to refetching the full catalogue.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final localization = context.localization;
    return BlocBuilder<ProductsCubit, ProductsState>(
      builder: (context, state) {
        if (state is ProductsSuccess || state is HomeProductsSuccess) {
          final products = state is ProductsSuccess
              ? state.products
              : (state as HomeProductsSuccess).products;
          if (products.isEmpty) {
            return SliverToBoxAdapter(
              child: AppStateView.empty(
                title: localization.no_products_yet,
                actionLabel: localization.retry,
                onAction: () => _retry(context),
              ),
            );
          }
          return ProductsGridView(products: products);
        }
        if (state is ProductsError) {
          final offline = looksLikeOfflineError(state.message);
          return SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xl),
              child: offline
                  ? AppStateView.offline(
                      title: localization.something_went_wrong,
                      message:
                          localization.network_request_failed_message,
                      actionLabel: localization.retry,
                      onAction: () => _retry(context),
                    )
                  : AppStateView.error(
                      title: localization.something_went_wrong,
                      message: localization.general_error,
                      actionLabel: localization.retry,
                      onAction: () => _retry(context),
                    ),
            ),
          );
        }
        return const ProductGridSkeleton.sliver();
      },
    );
  }

  void _retry(BuildContext context) {
    if (onRetry != null) {
      onRetry!();
    } else {
      context.read<ProductsCubit>().getProducts();
    }
  }
}
