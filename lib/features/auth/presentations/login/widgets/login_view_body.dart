import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/navigation_extension.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/routing/routes.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/core/widgets/custom_button.dart';
import 'package:fakahani/features/auth/presentations/register/presentation/view/widgets/have_an_account.dart';
import 'package:fakahani/features/auth/presentations/login/widgets/email_form_field_widget.dart';
import 'package:fakahani/features/auth/presentations/login/widgets/or_widget.dart';
import 'package:fakahani/features/auth/presentations/login/widgets/password_form_field_widget.dart';
import 'package:fakahani/features/auth/presentations/login/widgets/social_account_widget.dart';
import 'package:flutter/material.dart';

class LoginViewBody extends StatelessWidget {
  const LoginViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: verticalSpacing(standardAppBarBottomPadding)),
        SliverToBoxAdapter(child: EmailFormField()),
        SliverToBoxAdapter(child: verticalSpacing(standardVerticalPadding)),
        SliverToBoxAdapter(child: PasswordFormField()),
        SliverToBoxAdapter(child: verticalSpacing(standardVerticalPadding)),
        SliverToBoxAdapter(
          child: Text(
            context.localization.forgot_password,
            textAlign: TextAlign.end,
            style: TextStyleManager.semiBold13(
              context: context,
              color: ColorManager.mediumGreen,
            ),
          ),
        ),
        SliverToBoxAdapter(child: verticalSpacing(secondaryVerticalPadding)),
        SliverToBoxAdapter(
          child: CustomButton(
            text: context.localization.login,
            onPressed: () {},
          ),
        ),
        SliverToBoxAdapter(child: verticalSpacing(secondaryVerticalPadding)),
        SliverToBoxAdapter(
          child: HaveAnAccountWidget(
            title1: "${context.localization.do_not_have_account} ",
            title2: context.localization.create_account,
            onTap: () {
              context.pushNamed(Routes.registerView);
            },
          ),
        ),
        SliverToBoxAdapter(child: verticalSpacing(secondaryVerticalPadding)),
        SliverToBoxAdapter(child: OrWidget()),
        SliverToBoxAdapter(child: verticalSpacing(standardVerticalPadding)),
        SliverToBoxAdapter(child: SocialAccountWidget()),
      ],
    ).hPadding(standardHorizontalPadding);
  }
}
