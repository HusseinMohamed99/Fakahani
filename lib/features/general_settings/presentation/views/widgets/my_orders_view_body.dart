import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/gen/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class MyOrdersViewBody extends StatelessWidget {
  const MyOrdersViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverList.separated(
          itemBuilder: (context, index) => const MyOrderItem(),
          separatorBuilder: (context, index) => verticalSpacing(kSpacingSmall),
          itemCount: 10,
        ),
      ],
    ).allPadding(
      vPadding: kPaddingDefaultVertical.h,
      hPadding: kPaddingDefaultHorizontal.w,
    );
  }
}

class MyOrderItem extends StatelessWidget {
  const MyOrderItem({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 342,
      height: 110,
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(color: ColorManager.secondaryBackground),
      padding: EdgeInsets.only(left: 32.w, right: 5.w, top: 19.h, bottom: 19.h),
      child: Row(
        children: [
          Container(
            width: 66,
            height: 66,
            decoration: const ShapeDecoration(
              color: ColorManager.notificationShape,
              shape: OvalBorder(),
            ),
            child: Center(
              child: SvgPicture.asset(
                Assets.images.boxing,
                width: 30.w,
                height: 30.h,
              ),
            ),
          ),
          const SizedBox(width: 15),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'طلب رقم: 1234567#',
                style: TextStyleManager.bold13(
                  context: context,
                  color: ColorManager.darkBlack,
                ),
              ),
              Text(
                'تم الطلب :22 مارس ,2024',
                style: TextStyleManager.regular11(
                  context: context,
                  color: ColorManager.mediumGrey,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text.rich(
                    textAlign: TextAlign.center,
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'عدد الطلبات : ',
                          style: TextStyleManager.regular13(
                            context: context,
                            color: ColorManager.mediumGrey,
                          ),
                        ),

                         TextSpan(
                          text: '10',
                          style:  TextStyleManager.bold13(
                            context: context,
                            color: ColorManager.darkBlack,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 15),
                   Text(
                    '250 جنية',
                    style:  TextStyleManager.bold13(
                      context: context,
                      color: ColorManager.darkBlack,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const Spacer(),
          Align(
            alignment: Alignment.topLeft,
            child: GestureDetector(
              onTap: () {},
              child: SvgPicture.asset(
                Assets.images.arrowDown,
                width: 20.w,
                height: 20.h,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
