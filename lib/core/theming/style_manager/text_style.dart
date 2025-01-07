import 'package:fakahani/core/helpers/responsive/responsive_font_size.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/font_family.dart';
import 'package:fakahani/core/theming/style_manager/font_size.dart';
import 'package:fakahani/core/theming/style_manager/font_weight.dart';
import 'package:flutter/material.dart';

abstract class TextStyleManager {
  static TextStyle onBoardingTitleStyle(
      {required BuildContext context, Color? color}) {
    return TextStyle(
      color: color ?? ColorManager.black,
      fontSize: getResponsiveFontSize(context, fontSize: FontSizeHelper.s23),
      fontWeight: FontWeightHelper.bold,
      fontFamily: FontFamilyHelper.standardFont,
    );
  }

  static TextStyle onBoardingGrayTextStyle(
      {required BuildContext context, Color? color, FontWeight? fontWeight}) {
    return TextStyle(
      color: color ?? ColorManager.grey,
      fontSize: getResponsiveFontSize(context, fontSize: FontSizeHelper.s13),
      fontWeight: fontWeight ?? FontWeightHelper.semiBold,
      fontFamily: FontFamilyHelper.standardFont,
    );
  }

  static TextStyle onBoardingButtonStyle({required BuildContext context}) {
    return TextStyle(
      color: ColorManager.white,
      fontSize: getResponsiveFontSize(context, fontSize: FontSizeHelper.s16),
      fontWeight: FontWeightHelper.bold,
      fontFamily: FontFamilyHelper.standardFont,
    );
  }
}
