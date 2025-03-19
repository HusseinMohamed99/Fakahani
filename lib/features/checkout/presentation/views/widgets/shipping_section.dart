import 'package:fakahani/core/helpers/extensions/responsive_size_extension.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ShippingSection extends StatelessWidget {
  const ShippingSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        verticalSpacing(kSpacingXLarge),
        const ShippingItem(
          title: 'الدفع عند الاستلام',
          subTitle: 'التسليم من المكان',
          price: '50',
        ),
        verticalSpacing(kSpacingDefault),
        const ShippingItem(
          title: 'الدفع اونلاين',
          subTitle: 'يرجي تحديد طريقه الدفع',
          price: '100',
        ),
      ],
    );
  }
}

class ShippingItem extends StatelessWidget {
  const ShippingItem({
    super.key,
    required this.title,
    required this.subTitle,
    required this.price,
  });
  final String title, subTitle, price;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: context.width,
      padding: EdgeInsets.symmetric(
        vertical: kPaddingDefaultVertical.h,
        horizontal: kPaddingDefaultHorizontal.h,
      ),
      clipBehavior: Clip.antiAlias,
      decoration: ShapeDecoration(
        color: ColorManager.transparentGreen,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: kSpacingSmaller.w,
        children: [
          Container(
            width: 18.w,
            height: 18.h,
            decoration: const ShapeDecoration(
              shape: OvalBorder(
                side: BorderSide(color: ColorManager.mediumGrey),
              ),
            ),
          ),
          Expanded(
            child: Row(
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: kSpacingSmaller.h,
                  children: [
                    Text(
                      title,
                      style: TextStyleManager.semiBold13(
                        context: context,
                        color: ColorManager.darkBlack,
                      ),
                    ),
                    Text(
                      subTitle,
                      textAlign: TextAlign.right,
                      style: TextStyleManager.regular13(context: context),
                    ),
                  ],
                ),
                const Spacer(),
                Text(
                  '$price جنيه',
                  textAlign: TextAlign.end,
                  style: TextStyleManager.bold13(
                    context: context,
                    color: ColorManager.primaryGreen,
                  ),
                ),
              ],
            ).onlyPadding(
              leftPadding: kPaddingSmallHorizontal,
              rightPadding: kPaddingSmallHorizontal,
            ),
          ),
        ],
      ),
    );
  }
}
