import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/features/home/data/model/product_attributes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class ProductInfoCard extends StatelessWidget {
  const ProductInfoCard({super.key, required this.productEntity});
  final ProductEntity productEntity;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildRow(context, [
          _buildExpiryCard(context),
          _buildOrganicCard(context),
        ]),
        SizedBox(height: kSpacingDefault.h),
        _buildRow(context, [
          _buildCaloriesCard(context),
          _buildRatingCard(context),
        ]),
      ],
    );
  }

  Widget _buildRow(BuildContext context, List<Widget> children) {
    return Row(
      children:
          children
              .map(
                (child) => Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: kSpacingDefault.w / 2,
                    ),
                    child: child,
                  ),
                ),
              )
              .toList(),
    );
  }

  Widget _buildInfoContainer({
    required BuildContext context,
    required List<Widget> textWidgets,
    required String iconPath,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
      decoration: ShapeDecoration(
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: ColorManager.lighterGrey),
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: textWidgets,
            ),
          ),
          SvgPicture.asset(iconPath, width: 35.w, height: 35.h),
        ],
      ),
    );
  }

  Widget _buildExpiryCard(BuildContext context) {
    return _buildInfoContainer(
      context: context,
      iconPath: productImages[0],
      textWidgets: [
        Text(
          '${productEntity.expiryMonth} شهر',
          style: TextStyleManager.bold16(
            context: context,
            color: ColorManager.forestGreen,
          ),
        ),
        verticalSpacing(kSpacingSmaller),
        Text(
          'الصلاحية',
          style: TextStyleManager.semiBold13(
            context: context,
            color: ColorManager.greyishBlue,
          ),
        ),
      ],
    );
  }

  Widget _buildOrganicCard(BuildContext context) {
    return _buildInfoContainer(
      context: context,
      iconPath: productImages[1],
      textWidgets: [
        Text(
          '100%',
          style: TextStyleManager.bold16(
            context: context,
            color: ColorManager.forestGreen,
          ),
        ),
        verticalSpacing(kSpacingSmaller),
        Text(
          productEntity.isOrganic ? 'اورجانيك' : 'غير اورجانيك',
          style: TextStyleManager.semiBold13(
            context: context,
            color: ColorManager.greyishBlue,
          ),
        ),
      ],
    );
  }

  Widget _buildCaloriesCard(BuildContext context) {
    return _buildInfoContainer(
      context: context,
      iconPath: productImages[2],
      textWidgets: [
        Text(
          '${productEntity.numberOfCalories} كالورى',
          style: TextStyleManager.bold16(
            context: context,
            color: ColorManager.forestGreen,
          ),
        ),
        verticalSpacing(kSpacingSmaller),
        Text(
          '${productEntity.uintAmount} جرام',
          style: TextStyleManager.semiBold13(
            context: context,
            color: ColorManager.greyishBlue,
          ),
        ),
      ],
    );
  }

  Widget _buildRatingCard(BuildContext context) {
    return _buildInfoContainer(
      context: context,
      iconPath: productImages[3],
      textWidgets: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: '(${productEntity.ratingCount}) ',
                style: TextStyleManager.semiBold13(
                  context: context,
                  color: ColorManager.greyishBlue,
                ),
              ),
              TextSpan(
                text: '${productEntity.avgRating}',
                style: TextStyleManager.bold16(
                  context: context,
                  color: ColorManager.forestGreen,
                ),
              ),
            ],
          ),
          textAlign: TextAlign.right,
        ),
        verticalSpacing(kSpacingSmaller),
        Text(
          'Reviews',
          style: TextStyleManager.semiBold13(
            context: context,
            color: ColorManager.greyishBlue,
          ),
        ),
      ],
    );
  }
}
