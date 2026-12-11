import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/functions/remove_spacing.dart';
import 'package:fakahani/core/helpers/validations/validation_manager.dart';
import 'package:fakahani/core/widgets/custom_text_form_field.dart';
import 'package:fakahani/core/widgets/fakahani_icons.dart';
import 'package:flutter/material.dart';

class RegisterFullNameFormField extends StatelessWidget {
  const RegisterFullNameFormField({
    super.key,
    required this.fullNameController,
  });
  final TextEditingController fullNameController;

  @override
  Widget build(BuildContext context) {
    return CustomTextFormField(
      controller: fullNameController,
      onSaved: (value) => fullNameController.text = value!,
      validator: (value) {
        return ValidationManager.displayNameValidator(context, value!);
      },
      textInputType: TextInputType.name,
      hintText: context.localization.full_name,
      prefixIcon: const FakahaniIcon(FakahaniIconKind.user, size: 22),
      onChanged: (value) {
        onTextChanged(controller: fullNameController, value: value);
      },
    );
  }
}
