import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/snack_bar_extension.dart';
import 'package:fakahani/core/networking/errors/auth_error_messages.dart';
import 'package:fakahani/features/auth/presentations/logic/signup_cubit/signup_cubit.dart';
import 'package:flutter/material.dart';

void signup(SignupCubit signupCubit, BuildContext context) {
  if (signupCubit.formKey.currentState!.validate()) {
    signupCubit.formKey.currentState!.save();

    if (signupCubit.termsAccepted) {
      signupCubit.createUserWithEmailAndPassword(
        AuthErrorMessages(
          generalErrorMessage: context.localization.general_error,
          internetConnectionMessage:
              context.localization.network_request_failed_message,
          internalErrorMessage: context.localization.internal_error_message,
          tooManyRequestsMessage:
              context.localization.too_many_requests_message,
          userDisabledMessage: context.localization.user_disabled_message,
          operationNotAllowedMessage:
              context.localization.operation_not_allowed_message,
          invalidEmailMessage: context.localization.invalid_email_message,
          weakPasswordMessage: context.localization.weak_password_error,
          emailAlreadyInUseMessage:
              context.localization.email_already_inUse_error,
        ),
      );
    } else {
      context.showSnackBar(context.localization.terms_of_conditions_error);
    }
  } else {
    signupCubit.autovalidateMode = AutovalidateMode.always;
  }
}
