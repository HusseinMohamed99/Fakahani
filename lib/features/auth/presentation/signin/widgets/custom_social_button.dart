import 'package:fakahani/core/helpers/extensions/responsive_size_extension.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class CustomSocialButton extends StatelessWidget {
  const CustomSocialButton({
    super.key,
    required this.title,
    required this.icon,
    required this.onPressed,
  });
  final String title, icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: context.width,
      height: kButtonHeightPrimary.h,
      child: TextButton(
        style: TextButton.styleFrom(
          minimumSize: Size(context.width, kButtonHeightPrimary.h),
          maximumSize: Size(context.width, kButtonHeightPrimary.h),
          backgroundColor: ColorManager.softWhite,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(kBorderRadiusDefault).r,
            side: BorderSide(
              color: ColorManager.lighterGrey,
              width: 1.w,
            ),
          ),
        ),
        onPressed: onPressed,
        child: ListTile(
          visualDensity: const VisualDensity(
            vertical: VisualDensity.minimumDensity,
          ),
          leading: SvgPicture.asset(icon,
              width: kSizeSecondaryWidth.w, height: kSizeSecondaryHeight.h),
          title: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyleManager.semiBold16(
              context: context,
              color: ColorManager.darkBlack,
            ),
          ),
        ),
      ),
    );
  }
}
