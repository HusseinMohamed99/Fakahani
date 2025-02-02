import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/logic/products_cubit/products_cubit.dart';
import 'package:fakahani/core/widgets/custom_search_text_field.dart';
import 'package:fakahani/features/home/presentation/views/widgets/best_selling_grid_view_bloc_builder.dart';
import 'package:fakahani/features/home/presentation/views/widgets/best_selling_header.dart';
import 'package:fakahani/features/home/presentation/views/widgets/custom_home_app_bar.dart';
import 'package:fakahani/features/home/presentation/views/widgets/featured_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HomeViewBody extends StatefulWidget {
  const HomeViewBody({
    super.key,
  });

  @override
  State<HomeViewBody> createState() => _HomeViewBodyState();
}

class _HomeViewBodyState extends State<HomeViewBody> {
  void intiState() {
    super.initState();
    context.read<ProductsCubit>().getBestSellingProducts();
  }

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        const SliverToBoxAdapter(child: CustomHomeAppBar()),
        SliverToBoxAdapter(
          child: verticalSpacing(kSpacingDefault),
        ),
        const SliverToBoxAdapter(child: CustomSearchTextField()),
        SliverToBoxAdapter(
          child: verticalSpacing(kSpacingMedium),
        ),
        const SliverToBoxAdapter(child: FeaturedList()),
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
