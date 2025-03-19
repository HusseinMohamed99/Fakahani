import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class InActiveStepItem extends StatelessWidget {
  const InActiveStepItem({super.key, required this.index, required this.text});
  final String index, text;
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: kSpacingSmaller.w,
      children: [
        CircleAvatar(
          backgroundColor: ColorManager.lighterGrey,
          radius: 11.5,
          child: Text(
            index,
            style: TextStyleManager.semiBold13(
              context: context,
              color: ColorManager.primaryGreen,
            ),
          ),
        ),
        Text(
          text,
          style: TextStyleManager.semiBold13(
            context: context,
            color: ColorManager.primaryGreen,
          ),
        ),
      ],
    );
  }
}
