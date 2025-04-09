import 'package:fakahani/core/di/dependency_injection.dart';
import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/functions/get_dummy_product.dart';
import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/logic/products_cubit/products_cubit.dart';
import 'package:fakahani/core/logic/products_cubit/products_state.dart';
import 'package:fakahani/core/repos/products_repo/products_repo.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/core/widgets/custom_error_widget.dart';
import 'package:fakahani/core/widgets/custom_primary_app_bar.dart';
import 'package:fakahani/core/widgets/products_grid_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:skeletonizer/skeletonizer.dart';

class BestSellingViewBody extends StatelessWidget {
  const BestSellingViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          ProductsCubit(getIt.get<ProductsRepo>())..getBestSellingProducts(),
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: CustomPrimaryAppBar(
              title: context.localization.best_selling,
            ),
          ),
          SliverToBoxAdapter(child: verticalSpacing(kSpacingXLarge)),
          SliverToBoxAdapter(
            child: Text(
              context.localization.best_selling,
              textAlign: TextAlign.right,
              style: TextStyleManager.bold16(context: context).copyWith(
                color: ColorManager.darkBlack,
              ),
            ),
          ),
          SliverToBoxAdapter(child: verticalSpacing(kSpacingSmall)),
          BlocBuilder<ProductsCubit, ProductsState>(
      builder: (context, state) {
        if (state is ProductsSuccess) {
          return ProductsGridView(
            products: state.products,
          );
        } else if (state is ProductsError) {
          return SliverToBoxAdapter(
            child: CustomErrorWidget(errorMessage: state.message),
          );
        } else {
          return Skeletonizer.sliver(
            child: ProductsGridView(
              products: getDummyProducts(),
            ),
          );
        }
      },
    ),
        ],
      ).allPadding(
          vPadding: kPaddingDefaultVertical, hPadding: kPaddingDefaultHorizontal),
    );
  }
}
