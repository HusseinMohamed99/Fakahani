import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/theming/app_text_styles.dart';
import 'package:flutter/material.dart';

enum AppButtonVariant { primary, secondary, outlined, text }

/// The one button for the app. Variants are fixed through the named
/// constructors; colors come only from tokens. While [isLoading] the
/// button disables itself and shows a spinner instead of the label.
class AppButton extends StatelessWidget {
  const AppButton.primary({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
    this.backgroundColor,
    this.foregroundColor,
    this.fullWidth = true,
  }) : variant = AppButtonVariant.primary;

  const AppButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
    this.backgroundColor,
    this.foregroundColor,
    this.fullWidth = true,
  }) : variant = AppButtonVariant.secondary;

  const AppButton.outlined({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
    this.backgroundColor,
    this.foregroundColor,
    this.fullWidth = true,
  }) : variant = AppButtonVariant.outlined;

  const AppButton.text({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
    this.backgroundColor,
    this.foregroundColor,
    this.fullWidth = false,
  }) : variant = AppButtonVariant.text;

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading;
  final IconData? icon;

  /// Escape hatch for legacy callers that pass an explicit color.
  final Color? backgroundColor;
  final Color? foregroundColor;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final enabled = onPressed != null && !isLoading;
    final child = isLoading
        ? SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: foregroundColor ?? _foreground(colors),
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[Icon(icon, size: 20), Gaps.w8],
              Flexible(child: Text(label, textAlign: TextAlign.center)),
            ],
          );

    final button = switch (variant) {
      AppButtonVariant.primary || AppButtonVariant.secondary => ElevatedButton(
        onPressed: enabled ? onPressed : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor ?? _background(colors),
          foregroundColor: foregroundColor ?? _foreground(colors),
          disabledBackgroundColor: (backgroundColor ?? _background(colors))
              .withValues(alpha: 0.5),
          disabledForegroundColor: foregroundColor ?? _foreground(colors),
        ),
        child: child,
      ),
      AppButtonVariant.outlined => OutlinedButton(
        onPressed: enabled ? onPressed : null,
        child: child,
      ),
      AppButtonVariant.text => TextButton(
        onPressed: enabled ? onPressed : null,
        child: child,
      ),
    };

    return SizedBox(
      width: fullWidth ? double.infinity : null,
      height: variant == AppButtonVariant.text ? null : 54,
      child: button,
    );
  }

  Color _background(AppColors colors) => switch (variant) {
    AppButtonVariant.primary => colors.primary,
    AppButtonVariant.secondary => colors.secondary,
    _ => colors.primary,
  };

  Color _foreground(AppColors colors) => switch (variant) {
    AppButtonVariant.primary => colors.onPrimary,
    AppButtonVariant.secondary => colors.onSecondary,
    _ => colors.primary,
  };
}
