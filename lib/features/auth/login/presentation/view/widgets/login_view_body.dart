import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/responsive_size_extension.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/core/widgets/custom_button.dart';
import 'package:fakahani/core/widgets/custom_text_form_field.dart';
import 'package:fakahani/gen/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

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
        SliverToBoxAdapter(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: "${context.localization.do_not_have_account} ",
                  style: TextStyleManager.semiBold16(
                    context: context,
                    color: ColorManager.mediumGrey,
                  ),
                ),
                TextSpan(
                  text: context.localization.create_account,
                  style: TextStyleManager.semiBold16(
                    context: context,
                    color: ColorManager.primaryGreen,
                  ),
                ),
              ],
            ),
            textAlign: TextAlign.center,
          ),
        ),
        SliverToBoxAdapter(child: verticalSpacing(secondaryVerticalPadding)),
        SliverToBoxAdapter(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: Divider(
                  color: ColorManager.lighterGrey,
                ),
              ),
              Text(
                context.localization.or,
                textAlign: TextAlign.center,
                style: TextStyleManager.semiBold16(
                  context: context,
                  color: ColorManager.mediumGrey,
                ),
              ).hPadding(standardHorizontalPadding),
              Expanded(
                child: Divider(
                  color: ColorManager.lighterGrey,
                ),
              ),
            ],
          ),
        ),
        SliverToBoxAdapter(child: verticalSpacing(standardVerticalPadding)),
        SliverToBoxAdapter(
          child: TextButton.icon(
            style: TextButton.styleFrom(
              minimumSize: Size(context.width, buttonHeight.h),
              maximumSize: Size(context.width, buttonHeight.h),
              backgroundColor: ColorManager.softWhite,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(commonBorderRadius).r,
                side: BorderSide(
                  color: ColorManager.lighterGrey,
                  width: 1.w,
                ),
              ),
            ),
            onPressed: () {},
            label: Text(
              context.localization.continue_with_google,
              style: TextStyleManager.semiBold16(
                context: context,
                color: ColorManager.darkBlack,
              ),
            ),
            icon: SvgPicture.asset($AssetsImagesGen().googleIcons),
          ),
        ),
      ],
    ).hPadding(standardHorizontalPadding);
  }
}
