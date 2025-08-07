import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:flutter/material.dart';

extension SnackBarExtension on BuildContext {
  void showSnackBar(String message) {
    ScaffoldMessenger.of(this).showSnackBar(
     SnackBar(
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 1),
      backgroundColor: ColorManager.darkGrey,
      content: Text(
        message,
        style: TextStyleManager.bold13(context: this),
      ),
    ),
    );
  }
}

void onTap(BuildContext context) {
  // You Can Use
  context.showSnackBar('Tapped');

  // Instead Of
  ScaffoldMessenger.of(context).showSnackBar(
     SnackBar(
      backgroundColor: ColorManager.darkGrey,
      content: Text(
        'Tapped',
        style: TextStyleManager.bold13(context: context),
      ),
    ),
  );
}
