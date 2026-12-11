import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/navigation_extension.dart';
import 'package:fakahani/core/networking/errors/auth_error_messages.dart';
import 'package:fakahani/core/routing/routes.dart';
import 'package:fakahani/features/auth/presentation/logic/signin_cubit/signin_cubit.dart';
import 'package:fakahani/features/auth/presentation/signin/widgets/or_widget.dart';
import 'package:fakahani/features/auth/presentation/signin/widgets/signin_form_field.dart';
import 'package:fakahani/features/auth/presentation/signin/widgets/social_account_widget.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/features/auth/presentation/signup/widgets/have_an_account.dart';
import 'package:fakahani/features/auth/presentation/widgets/auth_hero_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SigninViewBody extends StatelessWidget {
  const SigninViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return AuthHeroShell(
      title: isArabic ? 'أهلًا بيك في فاكهاني' : 'Welcome back to Fakahani',
      subtitle: isArabic
          ? 'سجّل دخولك وكمل طلب فاكهتك الطازة'
          : 'Sign in and keep ordering your fresh fruit',
      onBack: SystemNavigator.pop,
      child: Form(
        key: context.read<SigninCubit>().formKey,
        autovalidateMode: context.read<SigninCubit>().autovalidateMode,
        child: Column(
          children: [
            const SigninFormField(),
            Gaps.h16,
            HaveAnAccountWidget(
              title1: '${context.localization.do_not_have_account} ',
              title2: context.localization.create_account,
              onTap: () {
                context.pushNamed(Routes.registerView);
              },
            ),
            Gaps.h20,
            const OrWidget(),
            Gaps.h16,
            SocialAccountWidget(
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
          ],
        ),
      ),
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
