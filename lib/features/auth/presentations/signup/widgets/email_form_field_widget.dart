import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/functions/remove_spacing.dart';
import 'package:fakahani/core/helpers/validations/validation_manager.dart';
import 'package:fakahani/core/widgets/custom_text_form_field.dart';
import 'package:flutter/material.dart';

class RegisterEmailFormField extends StatelessWidget {
  const RegisterEmailFormField({
    super.key,
    required this.emailController,
  });
  final TextEditingController emailController;
  @override
  Widget build(BuildContext context) {
    return CustomTextFormField(
      controller: emailController,
      onSaved: (value) => emailController.text = value!,
      validator: (value) {
        return ValidationManager.emailValidator(context, value!);
      },
      textInputType: TextInputType.emailAddress,
      hintText: context.localization.email,
      onChanged: (value) {
        onTextChanged(controller: emailController, value: value);
      },
    );
  }
}
