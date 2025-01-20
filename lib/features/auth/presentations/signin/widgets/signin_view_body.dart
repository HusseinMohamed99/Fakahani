import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/navigation_extension.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/networking/errors/auth_error_messages.dart';
import 'package:fakahani/core/routing/routes.dart';
import 'package:fakahani/features/auth/presentations/logic/signin_cubit/signin_cubit.dart';
import 'package:fakahani/features/auth/presentations/signin/widgets/or_widget.dart';
import 'package:fakahani/features/auth/presentations/signin/widgets/signin_form_field.dart';
import 'package:fakahani/features/auth/presentations/signin/widgets/social_account_widget.dart';
import 'package:fakahani/features/auth/presentations/signup/widgets/have_an_account.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SigninViewBody extends StatelessWidget {
  const SigninViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Form(
      key: context.read<SigninCubit>().formKey,
      autovalidateMode: context.read<SigninCubit>().autovalidateMode,
      child: CustomScrollView(
        slivers: [
          const SliverToBoxAdapter(child: SigninFormField()),
          SliverToBoxAdapter(
            child: HaveAnAccountWidget(
              title1: '${context.localization.do_not_have_account} ',
              title2: context.localization.create_account,
              onTap: () {
                context.pushNamed(Routes.registerView);
              },
            ),
          ),
          SliverToBoxAdapter(child: verticalSpacing(secondaryVerticalPadding)),
          const SliverToBoxAdapter(child: OrWidget()),
          SliverToBoxAdapter(child: verticalSpacing(standardVerticalPadding)),
          SliverToBoxAdapter(
            child: SocialAccountWidget(
              signInWithGoogle: () {
                signinWithGoogleMethod(context);
              },
              signInWithFacebook: () {
                signinWithFacebookMethod(context);
              },
              signInWithApple: () {
                signinWithAppleMethod(context);
              },
            ),
          ),
        ],
      ).hPadding(standardHorizontalPadding),
    );
  }

  void signinWithAppleMethod(BuildContext context) {
    context.read<SigninCubit>().signInWithApple();
  }

  void signinWithFacebookMethod(BuildContext context) {
    context.read<SigninCubit>().signInWithFacebook();
  }

  void signinWithGoogleMethod(BuildContext context) {
    context.read<SigninCubit>().signInWithGoogle(
          AuthErrorMessages(
            internetConnectionMessage:
                context.localization.network_request_failed_message,
            invalidCredentialMessage:
                context.localization.invalid_credential_message,
            cancelByUserMessage: context.localization.cancel_by_user_message,
            generalErrorMessage: context.localization.general_error,
            accountExistsMessage: context.localization.account_exists_message,
            userDisabledMessage: context.localization.user_disabled_message,
            operationNotAllowedMessage:
                context.localization.operation_not_allowed_message,
          ),
        );
  }
}
