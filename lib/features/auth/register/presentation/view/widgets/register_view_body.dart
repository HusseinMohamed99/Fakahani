import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/navigation_extension.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/widgets/custom_button.dart';
import 'package:fakahani/features/auth/core/widgets/have_an_account.dart';
import 'package:fakahani/features/auth/register/presentation/view/widgets/email_form_field_widget.dart';
import 'package:fakahani/features/auth/register/presentation/view/widgets/full_name_form_field_widget.dart';
import 'package:fakahani/features/auth/register/presentation/view/widgets/password_form_field_widget.dart';
import 'package:fakahani/features/auth/register/presentation/view/widgets/terms_of_conditions.dart';
import 'package:flutter/material.dart';

class RegisterViewBody extends StatelessWidget {
  const RegisterViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: verticalSpacing(standardAppBarBottomPadding)),
        SliverToBoxAdapter(child: RegisterFullNameFormField()),
        SliverToBoxAdapter(child: verticalSpacing(standardVerticalPadding)),
        SliverToBoxAdapter(child: RegisterEmailFormField()),
        SliverToBoxAdapter(child: verticalSpacing(standardVerticalPadding)),
        SliverToBoxAdapter(child: RegisterPasswordFormField()),
        SliverToBoxAdapter(child: verticalSpacing(standardVerticalPadding)),
        SliverToBoxAdapter(child: TermsOfConditions()),
        SliverToBoxAdapter(child: verticalSpacing(secondaryVerticalPadding)),
        SliverToBoxAdapter(
          child: CustomButton(
            text: context.localization.create_new_account,
            onPressed: () {},
          ),
        ),
        SliverToBoxAdapter(child: verticalSpacing(secondaryVerticalPadding)),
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
    ).hPadding(standardHorizontalPadding);
  }
}
