import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/navigation_extension.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/features/auth/presentation/logic/signup_cubit/signup_cubit.dart';
import 'package:fakahani/features/auth/presentation/signup/widgets/have_an_account.dart';
import 'package:fakahani/features/auth/presentation/signup/widgets/signup_form_field.dart';
import 'package:fakahani/features/auth/presentation/widgets/auth_hero_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Signup body (redesign): same hero shell + floating card as
/// login; form logic unchanged.
class SignupViewBody extends StatelessWidget {
  const SignupViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return AuthHeroShell(
      title: isArabic ? 'حساب جديد في فاكهاني' : 'Join Fakahani',
      subtitle: isArabic
          ? 'اعمل حسابك في ثواني واطلب فاكهة طازة لحد بابك'
          : 'Create your account in seconds, fresh fruit to your door',
      onBack: () => context.pop(),
      child: Form(
        key: context.read<SignupCubit>().formKey,
        autovalidateMode: context.read<SignupCubit>().autovalidateMode,
        child: Column(
          children: [
            const SignupFormField(),
            Gaps.h16,
            HaveAnAccountWidget(
              title1: '${context.localization.have_account} ',
              title2: context.localization.login,
              onTap: () {
                context.pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}
