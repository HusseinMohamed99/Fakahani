import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/widgets/custom_primary_app_bar.dart';
import 'package:fakahani/core/widgets/custom_search_text_field.dart';
import 'package:fakahani/features/home/presentation/views/widgets/best_selling_grid_view_bloc_builder.dart';
import 'package:fakahani/features/home/presentation/views/widgets/best_selling_header.dart';
import 'package:flutter/material.dart';

class ProductsViewBody extends StatelessWidget {
  const ProductsViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
            child: CustomPrimaryAppBar(
          title: context.localization.products,
          isLeading: false,
        )),
        SliverToBoxAdapter(
          child: verticalSpacing(kSpacingDefault),
        ),
        const SliverToBoxAdapter(child: CustomSearchTextField()),
        SliverToBoxAdapter(
          child: verticalSpacing(kSpacingMedium),
        ),
        const SliverToBoxAdapter(child: BestSellingHeader()),
        SliverToBoxAdapter(
          child: verticalSpacing(kSpacingSmall),
        ),
        const BestSellingGridViewBlocBuilder(),
      ],
    ).allPadding(
      vPadding: kPaddingDefaultVertical,
      hPadding: kPaddingDefaultHorizontal,
    );
  }
}
