import 'package:fakahani/core/helpers/responsive/responsive_font_size.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/font_family.dart';
import 'package:fakahani/core/theming/style_manager/font_size.dart';
import 'package:fakahani/core/theming/style_manager/font_weight.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

abstract class StyleManager {
  static TextStyle headlineLarge(context) {
    return TextStyle(
      fontWeight: FontWeightHelper.regular,
      fontFamily: FontFamilyHelper.standardFont,
      fontSize: getResponsiveFontSize(context, fontSize: FontSizeHelper.s32),
      height: 1.125.h,
    );
  }

  static TextStyle headlineMedium(context) {
    return TextStyle(
      fontSize: getResponsiveFontSize(context, fontSize: FontSizeHelper.s30),
      fontWeight: FontWeightHelper.regular,
      fontFamily: FontFamilyHelper.standardFont,
      height: 1.13.h,
    );
  }

  static TextStyle headlineSmall(context) {
    return TextStyle(
      fontSize: getResponsiveFontSize(context, fontSize: FontSizeHelper.s28),
      fontWeight: FontWeightHelper.regular,
      fontFamily: FontFamilyHelper.standardFont,
      height: 1.14.h,
    );
  }

  static TextStyle titleLarge(context) {
    return TextStyle(
      fontSize: getResponsiveFontSize(context, fontSize: FontSizeHelper.s24),
      fontWeight: FontWeightHelper.regular,
      fontFamily: FontFamilyHelper.standardFont,
      height: 1.17.h,
    );
  }

  static TextStyle titleMedium(context) {
    return TextStyle(
      fontSize: getResponsiveFontSize(context, fontSize: FontSizeHelper.s20),
      fontWeight: FontWeightHelper.regular,
      fontFamily: FontFamilyHelper.standardFont,
      height: 1.2.h,
    );
  }

  static TextStyle titleSmall(context) {
    return TextStyle(
      fontSize: getResponsiveFontSize(context, fontSize: FontSizeHelper.s18),
      fontWeight: FontWeightHelper.regular,
      fontFamily: FontFamilyHelper.standardFont,
      height: 1.22.h,
    );
  }

  static TextStyle labelLarge(context) {
    return TextStyle(
      fontSize: getResponsiveFontSize(context, fontSize: FontSizeHelper.s16),
      fontWeight: FontWeightHelper.regular,
      fontFamily: FontFamilyHelper.standardFont,
      height: 1.25.h,
    );
  }

  static TextStyle labeMedium(context) {
    return TextStyle(
      fontSize: getResponsiveFontSize(context, fontSize: FontSizeHelper.s14),
      fontWeight: FontWeightHelper.regular,
      fontFamily: FontFamilyHelper.standardFont,
      height: 1.28.h,
    );
  }

  static TextStyle labelSmall(context) {
    return TextStyle(
      fontSize: getResponsiveFontSize(context, fontSize: FontSizeHelper.s12),
      fontWeight: FontWeightHelper.regular,
      fontFamily: FontFamilyHelper.standardFont,
      height: 1.33.h,
    );
  }

  static TextStyle bodyLarge(context) {
    return TextStyle(
      fontSize: getResponsiveFontSize(context, fontSize: FontSizeHelper.s10),
      fontWeight: FontWeightHelper.regular,
      fontFamily: FontFamilyHelper.standardFont,
      height: 1.4.h,
    );
  }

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
