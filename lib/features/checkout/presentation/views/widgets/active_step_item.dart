import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ActiveStepItem extends StatelessWidget {
  const ActiveStepItem({super.key, required this.text});
  final String text;
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: kSpacingSmaller.w,
      children: [
        CircleAvatar(
          backgroundColor: ColorManager.primaryGreen,
          radius: 11.5,
          child: Icon(Icons.check, color: ColorManager.pureWhite, size: 14.sp),
        ),
        Text(
          text,
          style: TextStyleManager.bold13(
            context: context,
            color: ColorManager.primaryGreen,
          ),
        ),
      ],
    );
  }
}
