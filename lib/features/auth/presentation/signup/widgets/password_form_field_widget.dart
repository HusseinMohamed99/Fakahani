import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/functions/remove_spacing.dart';
import 'package:fakahani/core/helpers/validations/validation_manager.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/widgets/custom_text_form_field.dart';
import 'package:fakahani/core/widgets/fakahani_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class RegisterPasswordFormField extends StatelessWidget {
  const RegisterPasswordFormField({
    super.key,
    required this.passwordController,
    required this.visibilityIcon,
    this.suffixIconOnTap,
    required this.isPassword,
  });
  final TextEditingController passwordController;
  final IconData visibilityIcon;
  final Function()? suffixIconOnTap;
  final bool isPassword;

  @override
  Widget build(BuildContext context) {
    return CustomTextFormField(
      isPassword: isPassword,
      controller: passwordController,
      onSaved: (value) => passwordController.text = value!,
      validator: (value) {
        return ValidationManager.passwordValidator(context, value!);
      },
      textInputType: TextInputType.visiblePassword,
      hintText: context.localization.password,
      prefixIcon: const FakahaniIcon(FakahaniIconKind.lock, size: 22),
      textInputAction: TextInputAction.done,
      suffixIconOnTap: suffixIconOnTap,
      suffixIcon: Icon(
        visibilityIcon,
        color: ColorManager.lightGrey,
        size: kIconSizeDefault.sp,
      ),
      onChanged: (value) {
        onTextChanged(controller: passwordController, value: value);
      },
    );
  }
}
