import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class NotificationsNumberAndReading extends StatelessWidget {
  const NotificationsNumberAndReading({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            Text(
              'جديد',
              textAlign: TextAlign.right,
              style: TextStyleManager.bold16(
                context: context,
                color: ColorManager.darkBlack,
              ),
            ),
            Container(
              width: 22.w,
              height: 22.h,
              decoration:  const ShapeDecoration(
                color: ColorManager.notificationShape,
                shape: OvalBorder(),
              ),
              child: FittedBox(
                child: Text(
                  '2',
                  textAlign: TextAlign.right,
                  style: TextStyleManager.bold13(
                    context: context,
                    color: ColorManager.primaryGreen,
                  ),
                ),
              ),
            ),
          ],
        ),
        Text(
          'تحديد الكل مقروء',
          textAlign: TextAlign.center,
          style: TextStyleManager.regular13(
            context: context,
            color: ColorManager.greyishBlue,
          ),
        ),
      ],
    );
  }
}
