import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:flutter/material.dart';

class StepperSectionTitle extends StatelessWidget {
  const StepperSectionTitle({
    super.key,
    required this.title,
    required this.isActive,
  });
  final String title;
  final bool isActive;
  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style:
          isActive
              ? TextStyleManager.bold13(
                context: context,
              ).copyWith(color: ColorManager.primaryGreen)
              : TextStyleManager.bold13(context: context),
    );
  }
}
