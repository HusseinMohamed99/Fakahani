import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/widgets/custom_search_text_field.dart';
import 'package:fakahani/core/widgets/fruit_item.dart';
import 'package:fakahani/features/home/presentation/views/widgets/best_selling_header.dart';
import 'package:fakahani/features/home/presentation/views/widgets/custom_home_app_bar.dart';
import 'package:fakahani/features/home/presentation/views/widgets/featured_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HomeViewBody extends StatelessWidget {
  const HomeViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
          horizontal: kPaddingDefaultHorizontal.w,
          vertical: kPaddingDefaultVertical.h),
      child: CustomScrollView(
        slivers: [
          const SliverToBoxAdapter(child: CustomHomeAppBar()),
          SliverToBoxAdapter(
            child: verticalSpacing(kPaddingDefaultVertical),
          ),
          const SliverToBoxAdapter(child: CustomSearchTextField()),
          SliverToBoxAdapter(
            child: verticalSpacing(kPaddingMediumVertical),
          ),
          const SliverToBoxAdapter(child: FeaturedList()),
          SliverToBoxAdapter(
            child: verticalSpacing(kPaddingMediumVertical),
          ),
          const SliverToBoxAdapter(child: BestSellingHeader()),
          SliverToBoxAdapter(
            child: verticalSpacing(kPaddingSmallVertical),
          ),
          const SliverToBoxAdapter(child: FruitItem()),
        ],
      ),
    );
  }
}
