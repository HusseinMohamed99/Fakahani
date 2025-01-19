import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/snack_bar_extension.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/networking/errors/auth_error_messages.dart';
import 'package:fakahani/core/widgets/custom_button.dart';
import 'package:fakahani/features/auth/presentations/logic/signup_cubit/signup_cubit.dart';
import 'package:fakahani/features/auth/presentations/signup/widgets/email_form_field_widget.dart';
import 'package:fakahani/features/auth/presentations/signup/widgets/full_name_form_field_widget.dart';
import 'package:fakahani/features/auth/presentations/signup/widgets/password_form_field_widget.dart';
import 'package:fakahani/features/auth/presentations/signup/widgets/terms_of_conditions.dart';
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
      spacing: standardVerticalPadding,
      children: [
        RegisterFullNameFormField(
          fullNameController: signupCubit.nameController,
        ),
        RegisterEmailFormField(
          emailController: signupCubit.emailController,
        ),
        RegisterPasswordFormField(
          isPassword: isPassword,
          suffixIconOnTap: () {
            setState(() {
              changePassword();
            });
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
          text: context.localization.create_new_account,
          onPressed: () {
            if (signupCubit.formKey.currentState!.validate()) {
              signupCubit.formKey.currentState!.save();

              if (signupCubit.termsAccepted) {
                signupCubit.createUserWithEmailAndPassword(
                  AuthErrorMessages(
                    generalErrorMessage: context.localization.general_error,
                    internetConnectionMessage:
                        context.localization.network_request_failed_message,
                    internalErrorMessage:
                        context.localization.internal_error_message,
                    tooManyRequestsMessage:
                        context.localization.too_many_requests_message,
                    userDisabledMessage:
                        context.localization.user_disabled_message,
                    operationNotAllowedMessage:
                        context.localization.operation_not_allowed_message,
                    invalidEmailMessage:
                        context.localization.invalid_email_message,
                    weakPasswordMessage:
                        context.localization.weak_password_error,
                    emailAlreadyInUseMessage:
                        context.localization.email_already_inUse_error,
                  ),
                );
              } else {
                context.showSnackBar(
                    context.localization.terms_of_conditions_error);
              }
            } else {
              signupCubit.autovalidateMode = AutovalidateMode.always;
            }
          },
        ),
      ],
    ).vPadding(standardVerticalPadding);
  }
}
