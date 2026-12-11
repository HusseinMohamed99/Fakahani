import 'package:fakahani/core/widgets/app_button.dart';
import 'package:flutter/material.dart';

/// Legacy button kept for existing screens; delegates to
/// [AppButton.primary] so styling lives in one place.
class CustomButton extends StatelessWidget {
  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.textStyle,
    this.backgroundColor,
    this.foregroundColor,
  });

  final String text;
  final VoidCallback onPressed;
  final TextStyle? textStyle;
  final Color? backgroundColor;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) {
    return AppButton.primary(
      label: text,
      onPressed: onPressed,
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
    );
  }
}
