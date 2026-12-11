import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:flutter/gestures.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:flutter/material.dart';

class HaveAnAccountWidget extends StatelessWidget {
  const HaveAnAccountWidget({
    super.key,
    required this.title1,
    required this.title2,
    required this.onTap,
  });
  final String title1, title2;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: title1,
            style: TextStyleManager.semiBold16(
              context: context,
              color: context.colors.onSurfaceVariant,
            ),
          ),
          TextSpan(
            text: title2,
            style: TextStyleManager.semiBold16(
              context: context,
              color: context.colors.primary,
            ),
            recognizer: TapGestureRecognizer()..onTap = onTap,
          ),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}
