import 'package:fakahani/core/helpers/extensions/responsive_size_extension.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ShippingWidget extends StatelessWidget {
  const ShippingWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: kSpacingMedium.h,
      children: const [CashOnDelivery(), BuyNowPayLater()],
    );
  }
}

class CashOnDelivery extends StatelessWidget {
  const CashOnDelivery({super.key});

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
                      'الدفع عند الاستلام',
                      style: TextStyleManager.semiBold13(
                        context: context,
                        color: ColorManager.darkBlack,
                      ),
                    ),
                    Text(
                      'التسليم من المكان',
                      textAlign: TextAlign.right,
                      style: TextStyleManager.regular13(context: context),
                    ),
                  ],
                ),
                const Spacer(),
                Text(
                  '40 جنيه',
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

class BuyNowPayLater extends StatelessWidget {
  const BuyNowPayLater({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: context.width,
      padding: EdgeInsets.symmetric(
        vertical: kPaddingDefaultVertical.h,
        horizontal: kPaddingDefaultHorizontal.h,
      ),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: ColorManager.transparentGreen,
        border: Border.all(color: ColorManager.primaryGreen),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: kSpacingSmaller.w,
        children: [
          Container(
            width: 18.w,
            height: 18.h,
            decoration: const ShapeDecoration(
              color: ColorManager.primaryGreen,
              shape: OvalBorder(
                side: BorderSide(color: ColorManager.pureWhite, width: 4),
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
                      'اشتري الان وادفع لاحقا',
                      style: TextStyleManager.semiBold13(
                        context: context,
                        color: ColorManager.darkBlack,
                      ),
                    ),
                    Text(
                      'يرجي تحديد طريقه الدفع',
                      textAlign: TextAlign.right,
                      style: TextStyleManager.regular13(context: context),
                    ),
                  ],
                ),
                const Spacer(),
                Text(
                  'مجاني',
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
