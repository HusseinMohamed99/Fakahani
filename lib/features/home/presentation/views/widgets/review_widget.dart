import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/helpers/extensions/navigation_extension.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/routing/routes.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ReviewWidget extends StatelessWidget {
  const ReviewWidget({super.key, required this.productEntity});

  final ProductEntity productEntity;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: kSpacingSmall.w,
      children: [
        Icon(Icons.star, color: ColorManager.yellowishBrown, size: 24.sp),
        Text(
          productEntity.avgRating.toString(),
          style: TextStyleManager.semiBold13(
            context: context,
            color: ColorManager.darkBlack,
          ),
        ),
        Text(
          '(+${productEntity.ratingCount.toString()})',
          style: TextStyleManager.regular13(
            context: context,
            color: ColorManager.lightGreyishBrown,
          ),
        ),
        GestureDetector(
          onTap: () {
            context.pushNamed(Routes.reviewView, arguments: productEntity);
          },
          child: Text(
            'المراجعه',
            style: TextStyleManager.bold13(
              context: context,
              color: ColorManager.primaryGreen,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ],
    );
  }
}
