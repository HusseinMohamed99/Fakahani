import 'package:fakahani/core/helpers/extensions/navigation_extension.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/routing/routes.dart';
import 'package:fakahani/core/widgets/custom_search_text_field.dart';
import 'package:fakahani/features/home/presentation/views/widgets/best_selling_header.dart';
import 'package:fakahani/features/home/presentation/views/widgets/custom_home_app_bar.dart';
import 'package:fakahani/features/home/presentation/views/widgets/featured_list.dart';
import 'package:fakahani/features/home/presentation/views/widgets/products_grid_view_bloc_builder.dart';
import 'package:flutter/material.dart';

class HomeViewBody extends StatelessWidget {
  const HomeViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // TODO: Implement CustomHomeAppBar
        CustomHomeAppBar(
          onTap: () {
            context.pushNamed(Routes.statusPaymentView);
          },
        ),
        verticalSpacing(kSpacingDefault),
        Expanded(
          child: CustomScrollView(
            slivers: [
              const SliverToBoxAdapter(child: CustomSearchTextField()),
              SliverToBoxAdapter(child: verticalSpacing(kSpacingMedium)),
              const SliverToBoxAdapter(child: FeaturedList()),
              SliverToBoxAdapter(child: verticalSpacing(kSpacingMedium)),
              const SliverToBoxAdapter(child: BestSellingHeader()),
              SliverToBoxAdapter(child: verticalSpacing(kSpacingSmall)),
              const ProductsGridViewBlocBuilder(),
            ],
          ),
        ),
      ],
    ).allPadding(
      vPadding: kPaddingDefaultVertical,
      hPadding: kPaddingDefaultHorizontal,
    );
  }
}
