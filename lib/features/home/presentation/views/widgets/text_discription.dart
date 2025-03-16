import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:flutter/material.dart';

class TextDiscription extends StatelessWidget {
  const TextDiscription({super.key, required this.description});
  final String description;
  @override
  Widget build(BuildContext context) {
    return Text(
      description,

      style: TextStyleManager.regular13(
        context: context,
        color: ColorManager.greyishBlue,
      ),
    );
  }
}
