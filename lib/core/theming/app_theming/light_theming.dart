import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/font_family.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

ThemeData buildLightTheming() {
  return ThemeData(
    fontFamily: FontFamilyHelper.standardFont,
    scaffoldBackgroundColor: ColorManager.white,
    appBarTheme: AppBarTheme(
      backgroundColor: ColorManager.white,
      elevation: 0,
      centerTitle: true,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: ColorManager.white,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: ColorManager.white,
      ),
    ),
    colorScheme: ColorScheme.fromSeed(
      seedColor: ColorManager.green,
    ),
  );
}
