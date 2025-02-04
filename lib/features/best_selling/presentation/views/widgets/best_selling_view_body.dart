import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/functions/get_dummy_product.dart';
import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/core/widgets/custom_primary_app_bar.dart';
import 'package:fakahani/core/widgets/products_grid_view.dart';
import 'package:flutter/material.dart';

class BestSellingViewBody extends StatelessWidget {
  const BestSellingViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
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
        ProductsGridView(
          products: getDummyProducts(),
        ),
      ],
    ).allPadding(
        vPadding: kPaddingDefaultVertical, hPadding: kPaddingDefaultHorizontal);
  }
}
