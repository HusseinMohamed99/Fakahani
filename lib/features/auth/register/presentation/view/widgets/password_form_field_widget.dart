import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/widgets/custom_text_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class RegisterPasswordFormField extends StatelessWidget {
  const RegisterPasswordFormField({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return CustomTextFormField(
      isPassword: true,
      controller: TextEditingController(),
      textInputType: TextInputType.visiblePassword,
      hintText: context.localization.password,
      textInputAction: TextInputAction.done,
      suffixIcon: Icon(
        Icons.visibility,
        color: ColorManager.lightGrey,
        size: defaultIconSize.sp,
      ),
    );
  }
}
