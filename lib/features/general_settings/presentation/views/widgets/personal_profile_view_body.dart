import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/functions/get_user.dart';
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

class PersonalProfileViewBody extends StatelessWidget {
  const PersonalProfileViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        const SliverToBoxAdapter(child: ChangeNameAndEmailFormField()),
        SliverToBoxAdapter(child: verticalSpacing(kSpacingDefault)),
        const SliverToBoxAdapter(child: ChangePasswordWidget()),
        SliverToBoxAdapter(child: verticalSpacing(kButtonMaxHeight)),
        SliverToBoxAdapter(
          child: CustomButton(
            text: context.localization.save_changes,
            onPressed: () {},
          ),
        ),
      ],
    ).allPadding(
      vPadding: kPaddingDefaultVertical.h,
      hPadding: kPaddingDefaultHorizontal.w,
    );
  }
}

class ChangePasswordWidget extends StatelessWidget {
  const ChangePasswordWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: kSpacingSmall.h,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'تغيير كلمة المرور',
          style: TextStyleManager.semiBold13(
            context: context,
            color: ColorManager.darkBlack,
          ),
        ),
        CustomTextFormField(
          hintText: 'كلمة المرور الحالي',
          controller: TextEditingController(),
          suffixIcon: Icon(
            Icons.remove_red_eye,
            color: ColorManager.lighterGrey,
            size: 24.sp,
          ),
          suffixIconOnTap: () {},
        ),
        CustomTextFormField(
          hintText: 'كلمة المرور الجديده',
          controller: TextEditingController(),
          suffixIcon: Icon(
            Icons.remove_red_eye,
            color: ColorManager.lighterGrey,
            size: 24.sp,
          ),
          suffixIconOnTap: () {},
        ),
        CustomTextFormField(
          hintText: 'تأكيد كلمة المرور الجديده',
          controller: TextEditingController(),
          suffixIcon: Icon(
            Icons.remove_red_eye,
            color: ColorManager.lighterGrey,
            size: 24.sp,
          ),
          suffixIconOnTap: () {},
        ),
      ],
    );
  }
}

class ChangeNameAndEmailFormField extends StatelessWidget {
  const ChangeNameAndEmailFormField({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: kSpacingSmall.h,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.localization.personal_information,
          style: TextStyleManager.semiBold13(
            context: context,
            color: ColorManager.darkBlack,
          ),
        ),
        CustomTextFormField(
          hintText: getUser().name,
          controller: TextEditingController(),
          suffixIcon: SvgPicture.asset(Assets.images.edit),
          suffixIconOnTap: () {},
        ),
        CustomTextFormField(
          hintText: getUser().email,
          controller: TextEditingController(),
          suffixIcon: SvgPicture.asset(Assets.images.edit),
          suffixIconOnTap: () {},
        ),
      ],
    );
  }
}
