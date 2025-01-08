import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/widgets/custom_text_form_field.dart';
import 'package:flutter/material.dart';

class RegisterEmailFormField extends StatelessWidget {
  const RegisterEmailFormField({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return CustomTextFormField(
      controller: TextEditingController(),
      textInputType: TextInputType.emailAddress,
      hintText: context.localization.email,
    );
  }
}
