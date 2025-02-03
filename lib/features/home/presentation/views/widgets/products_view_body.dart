import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/core/widgets/custom_cached_network_image.dart';
import 'package:fakahani/core/widgets/custom_primary_app_bar.dart';
import 'package:fakahani/core/widgets/custom_search_text_field.dart';
import 'package:fakahani/features/home/presentation/views/widgets/best_selling_grid_view_bloc_builder.dart';
import 'package:fakahani/gen/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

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
        const SliverToBoxAdapter(child: ProductsHeader()),
        SliverToBoxAdapter(
          child: verticalSpacing(kSpacingSmall),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 90.h,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemBuilder: (context, index) {
                return const OurProductsHorizontalListView();
              },
              itemCount: 12,
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: verticalSpacing(kSpacingDefault),
        ),
        const BestSellingGridViewBlocBuilder(),
      ],
    ).allPadding(
      vPadding: kPaddingDefaultVertical,
      hPadding: kPaddingDefaultHorizontal,
    );
  }
}

class OurProductsHorizontalListView extends StatelessWidget {
  const OurProductsHorizontalListView({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        CustomCachedNetworkImageWidget(
          imageURL:
              'https://i5.walmartimages.com/seo/Fresh-Banana-Fruit-Each_5939a6fa-a0d6-431c-88c6-b4f21608e4be.f7cd0cc487761d74c69b7731493c1581.jpeg',
          width: 64.w,
          height: 64.h,
        ),
        const Spacer(),
        const Text(
          'افوكادو',
          textAlign: TextAlign.right,
          style: TextStyle(
            color: Color(0xFF0C0D0D),
            fontSize: 13,
            fontFamily: 'Cairo',
            fontWeight: FontWeight.w600,
            height: 1.70,
          ),
        ),
      ],
    ).onlyPadding(
      leftPadding: kPaddingSmallHorizontal.w,
    );
  }
}

class ProductsHeader extends StatelessWidget {
  const ProductsHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          'منتجاتنا',
          textAlign: TextAlign.right,
          style: TextStyleManager.bold16(context: context).copyWith(
            color: ColorManager.darkBlack,
          ),
        ),
        const Spacer(),
        IconButton(
            onPressed: () {},
            icon: SvgPicture.asset(Assets.images.swapHorizontal))
      ],
    );
  }
}
