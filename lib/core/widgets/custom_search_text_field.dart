import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/gen/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class CustomSearchTextField extends StatelessWidget {
  const CustomSearchTextField({super.key});

  @override
  Widget build(BuildContext context) {
    return TextField(
      // controller: controller,
      keyboardType: TextInputType.text,
      textInputAction: TextInputAction.done,

      decoration: InputDecoration(
        filled: true,
        fillColor: ColorManager.softWhite,
        hintText: context.localization.look_for,
        hintStyle: TextStyleManager.regular13(context: context).copyWith(
          color: ColorManager.mediumGrey,
        ),
        prefixIcon: SizedBox(
          width: secondaryWidth.w,
          height: secondaryHeight.h,
          child: Center(
            child: SvgPicture.asset(
              const $AssetsImagesGen().searchIcon,
            ),
          ),
        ),
        suffixIcon: SizedBox(
          width: secondaryWidth.w,
          height: secondaryHeight.h,
          child: Center(
            child: SvgPicture.asset(
              const $AssetsImagesGen().filterIcon,
            ),
          ),
        ),
        border: buildOutlineBorder(),
        enabledBorder: buildOutlineBorder(),
        focusedBorder: buildOutlineBorder(),
      ),
    );
  }

  OutlineInputBorder buildOutlineBorder({Color? color}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(formFieldBorderRadius).r,
      borderSide: BorderSide(
        width: 1.w,
        color: color ?? ColorManager.offWhite,
      ),
    );
  }
}
