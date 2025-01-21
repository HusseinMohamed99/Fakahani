import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/features/best_selling/presentation/views/best_selling_view.dart';
import 'package:flutter/material.dart';

class BestSellingViewBody extends StatelessWidget {
  const BestSellingViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return const CustomScrollView(
      slivers: [
        SliverPadding(
          padding: EdgeInsets.only(top: kPaddingDefaultVertical),
          sliver: SliverToBoxAdapter(
            child: CustomAppBar(),
          ),
        ),
      ],
    );
  }
}
