import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/padding.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/widgets/custom_text_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LoginViewBody extends StatelessWidget {
  const LoginViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: verticalSpacing(24)),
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
      ],
    ).hPadding(standardHorizontalPadding);
  }
}
