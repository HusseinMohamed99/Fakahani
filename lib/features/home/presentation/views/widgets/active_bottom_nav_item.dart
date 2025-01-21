import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class BottomNavItemActive extends StatelessWidget {
  const BottomNavItemActive(
      {super.key, required this.icon, required this.title});
  final String icon, title;
  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: 3,
      child: Center(
        child: Container(
          padding: EdgeInsets.only(left: kPaddingDefaultHorizontal.w),
          decoration: ShapeDecoration(
            color: ColorManager.softGray,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30).r,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: ShapeDecoration(
                  color: ColorManager.primaryGreen,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30).r,
                  ),
                ),
                child: Center(child: SvgPicture.asset(icon)),
              ),
              horizontalSpacing(kSpacingSmaller),
              Text(
                title,
                style: TextStyleManager.semiBold11(context: context).copyWith(
                  color: ColorManager.primaryGreen,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
