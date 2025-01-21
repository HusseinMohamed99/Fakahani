import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/widgets/fruit_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class BestSellingGridView extends StatelessWidget {
  const BestSellingGridView({super.key});

  @override
  Widget build(BuildContext context) {
    return SliverGrid.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 163 / 220,
        crossAxisSpacing: kSpacingDefault.w,
        mainAxisSpacing: kSpacingSmall.h,
      ),
      itemBuilder: (context, index) {
        return const FruitItem();
      },
      itemCount: 4,
    );
  }
}
