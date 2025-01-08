import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/font_family.dart';
import 'package:flutter/material.dart';

ThemeData buildLightTheming() {
  return ThemeData(
    fontFamily: FontFamilyHelper.standardFont,
    scaffoldBackgroundColor: ColorManager.white,
    colorScheme: ColorScheme.fromSeed(
      seedColor: ColorManager.green,
    ),
  );
}
