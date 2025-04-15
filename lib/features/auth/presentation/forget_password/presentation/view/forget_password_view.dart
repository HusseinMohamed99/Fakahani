import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/snack_bar_extension.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/functions/remove_spacing.dart';
import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/validations/validation_manager.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/networking/errors/auth_error_messages.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/core/widgets/custom_button.dart';
import 'package:fakahani/core/widgets/custom_secondary_app_bar.dart';
import 'package:fakahani/core/widgets/custom_text_form_field.dart';
import 'package:fakahani/features/auth/presentation/forget_password/presentation/logic/forget_password_cubit.dart';
import 'package:fakahani/features/auth/presentation/forget_password/presentation/logic/forget_password_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ForgetPasswordView extends StatelessWidget {
  const ForgetPasswordView({super.key});
  @override
  Widget build(BuildContext context) {
    final TextEditingController emailController = TextEditingController();
    return Scaffold(
      appBar: customSecondaryAppBar(
        context,
        title: context.localization.forgot_password,
      ),
      body: BlocConsumer<ForgetPasswordCubit, ForgetPasswordState>(
        listener: (context, state) {
          if (state is ForgetPasswordSuccess) {
            context.showSnackBar('تم ارسال رمز التحقق');
          } else if (state is ForgetPasswordError) {
            context.showSnackBar(state.error);
          }
        },
        builder: (context, state) {
          return Column(
            children: [
              Text(
                'لا تقلق ، ما عليك سوى كتابة رقم هاتفك وسنرسل رمز التحقق.',
                style: TextStyleManager.semiBold16(
                  context: context,
                  color: ColorManager.mediumGrey,
                ),
              ),
              verticalSpacing(kSpacingXXLarge),
              Form(
                key: context.read<ForgetPasswordCubit>().formKey,
                autovalidateMode:
                    context.read<ForgetPasswordCubit>().autovalidateMode,
                child: Expanded(
                  child: CustomScrollView(
                    slivers: [
                      SliverToBoxAdapter(
                        child: Column(
                          children: [
                            CustomTextFormField(
                              controller: emailController,
                              onSaved: (value) => emailController.text = value!,
                              validator: (value) {
                                return ValidationManager.emailValidator(
                                  context,
                                  value!,
                                );
                              },
                              textInputType: TextInputType.emailAddress,
                              hintText: context.localization.email,
                              onChanged: (value) {
                                onTextChanged(
                                  controller: emailController,
                                  value: value,
                                );
                              },
                            ),
                            verticalSpacing(kSpacingXXLarge * 2),
                            CustomButton(
                              text: context.localization.forgot_password,
                              onPressed: () {
                                if (context
                                    .read<ForgetPasswordCubit>()
                                    .formKey
                                    .currentState!
                                    .validate()) {
                                  context
                                      .read<ForgetPasswordCubit>()
                                      .formKey
                                      .currentState!
                                      .save();
                                  context
                                      .read<ForgetPasswordCubit>()
                                      .sendResetPasswordEmail();
                                } else {
                                  context
                                      .read<ForgetPasswordCubit>().autovalidateMode =
                                      AutovalidateMode.always;
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ).allPadding(
        vPadding: kPaddingDefaultHorizontal,
        hPadding: kPaddingDefaultHorizontal,
      ),
    );
  }
}
