import 'package:fakahani/core/di/dependency_injection.dart';
import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/logic/product_filter/product_filter.dart';
import 'package:fakahani/core/logic/products_cubit/products_cubit.dart';
import 'package:fakahani/core/logic/products_cubit/products_state.dart';
import 'package:fakahani/core/repos/products_repo/products_repo.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/widgets/app_section_header.dart';
import 'package:fakahani/core/widgets/app_state_view.dart';
import 'package:fakahani/core/widgets/custom_primary_app_bar.dart';
import 'package:fakahani/core/widgets/product_grid_skeleton.dart';
import 'package:fakahani/core/widgets/products_grid_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Full best-selling list (server `sellingCount` order) with
/// the same identity cards and states as home.
class BestSellingViewBody extends StatelessWidget {
  const BestSellingViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    final localization = context.localization;
    return BlocProvider(
      create: (context) =>
          ProductsCubit(getIt.get<ProductsRepo>())
            ..getBestSellingProducts(),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.pageHorizontal,
          vertical: AppSpacing.md,
        ),
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: CustomPrimaryAppBar(
                title: localization.best_selling,
              ),
            ),
            const SliverToBoxAdapter(child: Gaps.h16),
            SliverToBoxAdapter(
              child: AppSectionHeader(title: localization.best_selling),
            ),
            const SliverToBoxAdapter(child: Gaps.h12),
            BlocBuilder<ProductsCubit, ProductsState>(
              builder: (context, state) {
                if (state is ProductsSuccess) {
                  if (state.products.isEmpty) {
                    return SliverToBoxAdapter(
                      child: AppStateView.empty(
                        title: localization.no_products_yet,
                        actionLabel: localization.retry,
                        onAction: () => context
                            .read<ProductsCubit>()
                            .getBestSellingProducts(),
                      ),
                    );
                  }
                  return ProductsGridView(products: state.products);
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
                                .getBestSellingProducts(),
                          )
                        : AppStateView.error(
                            title: localization.something_went_wrong,
                            message: localization.general_error,
                            actionLabel: localization.retry,
                            onAction: () => context
                                .read<ProductsCubit>()
                                .getBestSellingProducts(),
                          ),
                  );
                }
                return const ProductGridSkeleton.sliver();
              },
            ),
            const SliverToBoxAdapter(child: Gaps.h24),
          ],
        ),
      ),
    );
  }
}
