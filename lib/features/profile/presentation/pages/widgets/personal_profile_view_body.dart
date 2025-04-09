import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/functions/get_user.dart';
import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/core/widgets/custom_button.dart';
import 'package:fakahani/core/widgets/custom_text_form_field.dart';
import 'package:fakahani/features/auth/domain/entities/user_entity.dart';
import 'package:fakahani/features/profile/presentation/logic/profile_cubit.dart';
import 'package:fakahani/gen/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class PersonalProfileViewBody extends StatelessWidget {
  const PersonalProfileViewBody({
    super.key,
    required this.nameController,
    required this.emailController,
    required this.newPasswordController,
    required this.confirmPasswordController,
    required this.user,
  });

  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController newPasswordController;
  final TextEditingController confirmPasswordController;
  final UserEntity user;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Column(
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
                hintText: context.localization.full_name,
                controller: nameController,
                suffixIcon: SvgPicture.asset(Assets.images.edit),
                suffixIconOnTap: () {},
              ),
              CustomTextFormField(
                hintText: context.localization.email,
                controller: emailController,
                suffixIcon: SvgPicture.asset(Assets.images.edit),
                suffixIconOnTap: () {},
              ),
            ],
          ),
        ),
        SliverToBoxAdapter(child: verticalSpacing(kSpacingDefault)),
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.localization.change_password,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              CustomTextFormField(
                hintText: context.localization.new_password,
                controller: newPasswordController,
                isPassword: true,
                suffixIcon: Icon(
                  Icons.remove_red_eye,
                  color: ColorManager.lighterGrey,
                  size: 24.sp,
                ),
                suffixIconOnTap: () {},
              ),
              const SizedBox(height: 12),
              CustomTextFormField(
                hintText: context.localization.confirm_password,
                controller: confirmPasswordController,
                isPassword: true,
                suffixIcon: Icon(
                  Icons.remove_red_eye,
                  color: ColorManager.lighterGrey,
                  size: 24.sp,
                ),
                suffixIconOnTap: () {},
              ),
            ],
          ),
        ),
        SliverToBoxAdapter(child: verticalSpacing(kButtonMaxHeight)),
        SliverToBoxAdapter(
          child: CustomButton(
            text: context.localization.save_changes,
            onPressed: () {
              final name = nameController.text.trim();
              final email = emailController.text.trim();
              final newPass = newPasswordController.text.trim();
              final confirmPass = confirmPasswordController.text.trim();

              if (newPass.isNotEmpty && newPass != confirmPass) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(context.localization.password_does_not_match),
                  ),
                );
                return;
              }
              user.name = name;
              user.email = email;
              context.read<ProfileCubit>().updateProfile(user);
              if (newPass.isNotEmpty) {
                context.read<ProfileCubit>().changePassword(newPass);
              }
            },
          ),
        ),
      ],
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
