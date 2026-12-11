import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/widgets/custom_button.dart';
import 'package:fakahani/features/auth/presentation/logic/signup_cubit/signup_cubit.dart';
import 'package:fakahani/features/auth/presentation/signup/functions/signup_functions.dart';
import 'package:fakahani/features/auth/presentation/signup/widgets/email_form_field_widget.dart';
import 'package:fakahani/features/auth/presentation/signup/widgets/full_name_form_field_widget.dart';
import 'package:fakahani/features/auth/presentation/signup/widgets/password_form_field_widget.dart';
import 'package:fakahani/features/auth/presentation/signup/widgets/terms_of_conditions.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SignupFormField extends StatefulWidget {
  const SignupFormField({super.key});

  @override
  State<SignupFormField> createState() => _SignupFormFieldState();
}

class _SignupFormFieldState extends State<SignupFormField> {
  bool isPassword = true;
  IconData? suffix = Icons.visibility_off;

  void changePassword() {
    isPassword = !isPassword;
    suffix = isPassword ? Icons.visibility : Icons.visibility_off;
  }

  late TextEditingController fullNameController;
  late TextEditingController emailController;
  late TextEditingController passwordController;
  @override
  void initState() {
    super.initState();
    fullNameController = context.read<SignupCubit>().nameController;
    emailController = context.read<SignupCubit>().emailController;
    passwordController = context.read<SignupCubit>().passwordController;
  }

  @override
  Widget build(BuildContext context) {
    final signupCubit = context.read<SignupCubit>();
    return Column(
      spacing: kPaddingDefaultVertical,
      children: [
        RegisterFullNameFormField(
          fullNameController: signupCubit.nameController,
        ),
        RegisterEmailFormField(emailController: signupCubit.emailController),
        RegisterPasswordFormField(
          isPassword: isPassword,
          suffixIconOnTap: () {
            setState(changePassword);
          },
          visibilityIcon: suffix!,
          passwordController: signupCubit.passwordController,
        ),
        TermsOfConditions(
          onTermsAccepted: (value) {
            signupCubit.termsAccepted = value;
          },
        ),
        CustomButton(
          backgroundColor: context.colors.accent,
          foregroundColor: context.colors.onAccent,
          text: context.localization.create_new_account,
          onPressed: () {
            signup(signupCubit, context);
          },
        ),
      ],
    ).vPadding(kPaddingDefaultVertical);
  }
}
