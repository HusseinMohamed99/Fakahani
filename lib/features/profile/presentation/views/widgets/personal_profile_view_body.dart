import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/core/widgets/custom_text_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PersonalProfileViewBody extends StatelessWidget {
  const PersonalProfileViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Text(
            context.localization.personal_information,
            style: TextStyleManager.semiBold13(
              context: context,
              color: ColorManager.darkBlack,
            ),
          ).onlyPadding(bottomPadding: kPaddingSmallVertical.h),
        ),
        const SliverFillRemaining(
          hasScrollBody: false,
          child: ChangeNameAndEmailFormField(),
        ),
      ],
    ).allPadding(
      vPadding: kPaddingDefaultVertical.h,
      hPadding: kPaddingDefaultHorizontal.w,
    );
  }
}

class ChangeNameAndEmailFormField extends StatelessWidget {
  const ChangeNameAndEmailFormField({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CustomTextFormField(
          hintText: 'أحمد',
          controller: TextEditingController(),
        ),
        verticalSpacing(kSpacingSmall.h),
        CustomTextFormField(
          hintText: 'mail@fakahani.com',
          controller: TextEditingController(),
        ),
      ],
    );
  }
}
