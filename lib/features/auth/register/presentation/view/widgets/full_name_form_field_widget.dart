import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/widgets/custom_text_form_field.dart';
import 'package:flutter/material.dart';

class RegisterFullNameFormField extends StatelessWidget {
  const RegisterFullNameFormField({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return CustomTextFormField(
      controller: TextEditingController(),
      textInputType: TextInputType.name,
      hintText: context.localization.full_name,
    );
  }
}
