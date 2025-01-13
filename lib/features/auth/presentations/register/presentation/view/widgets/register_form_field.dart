import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/widgets/custom_button.dart';
import 'package:fakahani/features/auth/presentations/logic/signup_cubit/signup_cubit.dart';
import 'package:fakahani/features/auth/presentations/register/presentation/view/widgets/email_form_field_widget.dart';
import 'package:fakahani/features/auth/presentations/register/presentation/view/widgets/full_name_form_field_widget.dart';
import 'package:fakahani/features/auth/presentations/register/presentation/view/widgets/password_form_field_widget.dart';
import 'package:fakahani/features/auth/presentations/register/presentation/view/widgets/terms_of_conditions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class RegisterFormField extends StatelessWidget {
  const RegisterFormField({super.key});

  @override
  Widget build(BuildContext context) {
    final signupCubit = context.read<SignupCubit>();
    return Column(
      spacing: standardVerticalPadding,
      children: [
        RegisterFullNameFormField(
          fullNameController: signupCubit.nameController,
        ),
        RegisterEmailFormField(
          emailController: signupCubit.emailController,
        ),
        RegisterPasswordFormField(
          passwordController: signupCubit.passwordController,
        ),
        TermsOfConditions(),
        CustomButton(
          text: context.localization.create_new_account,
          onPressed: () {
            if (signupCubit.formKey.currentState!.validate()) {
              signupCubit.formKey.currentState!.save();
              signupCubit.createUserWithEmailAndPassword(
                signupCubit.emailController.text,
                signupCubit.passwordController.text,
                signupCubit.nameController.text,
              );
            } else {
              // signupCubit.autovalidateMode == AutovalidateMode.always;
            }
          },
        ),
      ],
    ).vPadding(standardVerticalPadding);
  }
}
