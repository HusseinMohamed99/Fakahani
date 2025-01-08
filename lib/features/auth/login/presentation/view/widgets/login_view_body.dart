import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/core/widgets/custom_button.dart';
import 'package:fakahani/core/widgets/custom_text_form_field.dart';
import 'package:fakahani/features/auth/login/presentation/view/widgets/custom_social_button.dart';
import 'package:fakahani/features/auth/login/presentation/view/widgets/do_not_have_an_account.dart';
import 'package:fakahani/features/auth/login/presentation/view/widgets/or_widget.dart';
import 'package:fakahani/gen/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LoginViewBody extends StatelessWidget {
  const LoginViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: verticalSpacing(standardAppBarBottomPadding)),
        SliverToBoxAdapter(
          child: CustomTextFormField(
            controller: TextEditingController(),
            textInputType: TextInputType.emailAddress,
            hintText: context.localization.email,
          ),
        ),
        SliverToBoxAdapter(child: verticalSpacing(standardVerticalPadding)),
        SliverToBoxAdapter(
          child: CustomTextFormField(
            controller: TextEditingController(),
            textInputType: TextInputType.visiblePassword,
            hintText: context.localization.password,
            textInputAction: TextInputAction.done,
            suffixIcon: Icon(
              Icons.visibility,
              color: ColorManager.lightGrey,
              size: 24.sp,
            ),
          ),
        ),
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
        SliverToBoxAdapter(child: DoNotHaveAnAccountWidget()),
        SliverToBoxAdapter(child: verticalSpacing(secondaryVerticalPadding)),
        SliverToBoxAdapter(child: OrWidget()),
        SliverToBoxAdapter(child: verticalSpacing(standardVerticalPadding)),
        SliverToBoxAdapter(
          child: Column(
            spacing: standardVerticalPadding,
            children: [
              CustomSocialButton(
                icon: $AssetsImagesGen().googleIcons,
                title: context.localization.continue_with_google,
                onPressed: () {},
              ),
              CustomSocialButton(
                icon: $AssetsImagesGen().appleIcons,
                title: context.localization.continue_with_apple,
                onPressed: () {},
              ),
              CustomSocialButton(
                icon: $AssetsImagesGen().facebookIcons,
                title: context.localization.continue_with_facebook,
                onPressed: () {},
              ),
            ],
          ),
        ),
      ],
    ).hPadding(standardHorizontalPadding);
  }
}
