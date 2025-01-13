import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/navigation_extension.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/features/auth/presentations/logic/signup_cubit/signup_cubit.dart';
import 'package:fakahani/features/auth/presentations/register/widgets/have_an_account.dart';
import 'package:fakahani/features/auth/presentations/register/widgets/register_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class RegisterViewBody extends StatelessWidget {
  const RegisterViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Form(
      key: context.read<SignupCubit>().formKey,
      autovalidateMode: context.read<SignupCubit>().autovalidateMode,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: RegisterFormField()),
          SliverToBoxAdapter(
            child: HaveAnAccountWidget(
              title1: "${context.localization.have_account} ",
              title2: context.localization.login,
              onTap: () {
                context.pop();
              },
            ),
          ),
        ],
      ).hPadding(standardHorizontalPadding),
    );
  }
}
