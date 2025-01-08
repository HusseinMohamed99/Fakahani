import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomTextFormField extends StatelessWidget {
  const CustomTextFormField({
    super.key,
    required this.hintText,
  });
  final String hintText;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      decoration: InputDecoration(
        filled: true,
        fillColor: ColorManager.secondaryWhite,
        hintText: hintText,
        hintStyle: TextStyleManager.bold13(context: context),
        contentPadding: EdgeInsets.symmetric(
          horizontal: 20.w,
          vertical: 15.h,
        ),
        border: buildOutlineBorder(),
        enabledBorder: buildOutlineBorder(),
        focusedBorder: buildOutlineBorder(),
        disabledBorder: buildOutlineBorder(),
        focusedErrorBorder: buildOutlineBorder(color: ColorManager.red),
        errorBorder: buildOutlineBorder(color: ColorManager.red),
      ),
    );
  }

  OutlineInputBorder buildOutlineBorder({Color? color}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(4).r,
      borderSide: BorderSide(
        width: 1.w,
        color: color ?? ColorManager.offWhite,
      ),
    );
  }
}
