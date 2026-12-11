import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/theming/app_text_styles.dart';
import 'package:flutter/material.dart';

/// Shared text field (redesign): identity tokens, soft lavender
/// fill, magenta focus ring, rounded-xl corners — same look on
/// login, signup, checkout and profile. Validators/logic are the
/// callers', unchanged.
class CustomTextFormField extends StatelessWidget {
  const CustomTextFormField({
    super.key,
    required this.hintText,
    this.textInputType,
    this.controller,
    this.textInputAction,
    this.suffixIcon,
    this.isPassword,
    this.onSaved,
    this.validator,
    this.suffixIconOnTap,
    this.onChanged,
    this.prefixIcon,
    this.onFieldSubmitted,
  });
  final String hintText;
  final TextInputType? textInputType;
  final TextEditingController? controller;
  final TextInputAction? textInputAction;
  final Widget? suffixIcon;
  final Widget? prefixIcon;
  final bool? isPassword;
  final void Function(String?)? onSaved;
  final String? Function(String?)? validator;
  final Function()? suffixIconOnTap;
  final void Function(String)? onChanged;
  final void Function(String)? onFieldSubmitted;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    OutlineInputBorder border(Color color, [double width = 1]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return TextFormField(
      onChanged: onChanged,
      obscuringCharacter: '*',
      controller: controller ?? TextEditingController(),
      keyboardType: textInputType ?? TextInputType.text,
      textInputAction: textInputAction ?? TextInputAction.next,
      onSaved: onSaved,
      onFieldSubmitted: onFieldSubmitted,
      obscureText: isPassword ?? false,
      validator:
          validator ??
          (v) {
            if (v == null || v.isEmpty) {
              return 'هذا الحقل مطلوب';
            }
            return null;
          },
      style: context.textStyles.bodyLarge.copyWith(fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        filled: true,
        fillColor: colors.surfaceVariant.withValues(alpha: 0.55),
        hintText: hintText,
        hintStyle: context.textStyles.bodyMedium.copyWith(
          color: colors.onSurfaceVariant,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md + 2,
        ),
        suffixIcon: suffixIcon == null
            ? null
            : IconButton(onPressed: suffixIconOnTap, icon: suffixIcon!),
        prefixIcon: prefixIcon == null
            ? null
            : Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: AppSpacing.md,
                  end: AppSpacing.xs,
                ),
                child: prefixIcon,
              ),
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
        border: border(colors.border),
        enabledBorder: border(colors.border),
        focusedBorder: border(colors.primary, 1.8),
        disabledBorder: border(colors.border),
        focusedErrorBorder: border(colors.error, 1.8),
        errorBorder: border(colors.error),
      ),
    );
  }
}
