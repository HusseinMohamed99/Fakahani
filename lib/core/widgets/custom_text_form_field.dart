import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomTextFormField extends StatelessWidget {
  const CustomTextFormField({
    super.key,
    required this.hintText,
    this.textInputType,
    this.controller,
    this.textInputAction,
    this.suffixIcon,
    this.isPassword,
    this.onSaved,
    this.validator,
    this.suffixIconOnTap,
    this.onChanged,
    this.prefixIcon,
    this.onFieldSubmitted,
  });
  final String hintText;
  final TextInputType? textInputType;
  final TextEditingController? controller;
  final TextInputAction? textInputAction;
  final Widget? suffixIcon;
  final Widget? prefixIcon;
  final bool? isPassword;
  final void Function(String?)? onSaved;
  final String? Function(String?)? validator;
  final Function()? suffixIconOnTap;
  final void Function(String)? onChanged;
 final void Function(String)? onFieldSubmitted;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      onChanged: onChanged,
      obscuringCharacter: '*',
      controller: controller ?? TextEditingController(),
      keyboardType: textInputType ?? TextInputType.text,
      textInputAction: textInputAction ?? TextInputAction.next,
      onSaved: onSaved,
      onFieldSubmitted: onFieldSubmitted,
      obscureText: isPassword ?? false,
      validator:
          validator ??
          (v) {
            if (v == null || v.isEmpty) {
              return 'هذا الحقل مطلوب';
            }
            return null;
          },
      style: TextStyleManager.semiBold16(
        context: context,
        color: ColorManager.darkBlack,
      ),
      decoration: InputDecoration(
        filled: true,
        fillColor: ColorManager.softWhite,
        hintText: hintText,
        hintStyle: TextStyleManager.bold13(context: context),
        contentPadding: EdgeInsets.symmetric(
          horizontal: kPaddingContentHorizontal.w,
          vertical: kPaddingContentVertical.h,
        ),
        suffixIcon:
            suffixIcon == null
                ? null
                : IconButton(onPressed: suffixIconOnTap, icon: suffixIcon!),
        prefixIcon:
            prefixIcon == null
                ? null
                : IconButton(onPressed: () {}, icon: prefixIcon!),
        border: buildOutlineBorder(),
        enabledBorder: buildOutlineBorder(),
        focusedBorder: buildOutlineBorder(),
        disabledBorder: buildOutlineBorder(),
        focusedErrorBorder: buildOutlineBorder(color: ColorManager.errorRed),
        errorBorder: buildOutlineBorder(color: ColorManager.errorRed),
      ),
    );
  }

  OutlineInputBorder buildOutlineBorder({Color? color}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(kBorderRadiusRounded).r,
      borderSide: BorderSide(width: 1.w, color: color ?? ColorManager.offWhite),
    );
  }
}
