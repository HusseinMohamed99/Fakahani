import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/core/widgets/custom_cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class NotificationsItem extends StatelessWidget {
  const NotificationsItem({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 13,
      children: [
        Container(
          width: 59.w,
          height: 59.h,
          decoration: const ShapeDecoration(
            color: ColorManager.notificationShape,
            shape: OvalBorder(),
          ),
          child: const CustomCachedNetworkImageWidget(imageURL: ''),
        ),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: ' خصم ',
                  style: TextStyleManager.semiBold13(
                    context: context,
                    color: ColorManager.darkBlack,
                  ),
                ),
                TextSpan(
                  text: '50%',
                  style: TextStyleManager.semiBold16(
                    context: context,
                    color: ColorManager.brightRed,
                  ),
                ),
                TextSpan(
                  text: ' علي اسعار الفواكه بمناسبه العيد',
                  style: TextStyleManager.semiBold13(
                    context: context,
                    color: ColorManager.darkBlack,
                  ),
                ),
              ],
            ),
            textAlign: TextAlign.right,
          ),
        ),
        Text(
          '9 صباحا',
          textAlign: TextAlign.right,
          style: TextStyleManager.regular13(
            context: context,
            color: ColorManager.greyishBlue,
          ),
        ),
      ],
    );
  }
}
