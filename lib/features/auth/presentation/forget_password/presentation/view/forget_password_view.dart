import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/navigation_extension.dart';
import 'package:fakahani/core/helpers/extensions/snack_bar_extension.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/functions/remove_spacing.dart';
import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/validations/validation_manager.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/networking/errors/auth_error_messages.dart';
import 'package:fakahani/core/routing/routes.dart';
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
    return Scaffold(
      appBar: customSecondaryAppBar(
        context,
        title: context.localization.forgot_password,
      ),
      body:
          BlocConsumer<ForgetPasswordCubit, ForgetPasswordState>(
            listener: (context, state) {
              if (state is ForgetPasswordSuccess) {
                context.showSnackBar(context.localization.forgot_password_sent);

                Future.delayed(const Duration(seconds: 3), () {
                  if (!context.mounted) return;
                  context.pushReplacementNamed(Routes.loginView);
                });
              } else if (state is ForgetPasswordError) {
                context.showSnackBar(state.error);
              }
            },
            builder: (context, state) {
              return Column(
                children: [
                  Text(
                    context.localization.forgot_password_instructions,
                    style: TextStyleManager.semiBold16(
                      context: context,
                      color: ColorManager.mediumGrey,
                    ),
                  ),
                  verticalSpacing(kSpacingXXLarge),
                  Expanded(
                    child: Form(
                      key: context.read<ForgetPasswordCubit>().formKey,
                      autovalidateMode: context
                          .read<ForgetPasswordCubit>()
                          .autovalidateMode,
                      child: CustomScrollView(
                        slivers: [
                          SliverToBoxAdapter(
                            child: Column(
                              children: [
                                CustomTextFormField(
                                  controller: context
                                      .read<ForgetPasswordCubit>()
                                      .emailController,
                                  onSaved: (value) =>
                                      context
                                              .read<ForgetPasswordCubit>()
                                              .emailController
                                              .text =
                                          value!,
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
                                      controller: context
                                          .read<ForgetPasswordCubit>()
                                          .emailController,
                                      value: value,
                                    );
                                  },
                                ),
                                verticalSpacing(kSpacingXXLarge * 2),
                                CustomButton(
                                  text: context.localization.forgot_password,
                                  onPressed: () {
                                    context
                                        .read<ForgetPasswordCubit>()
                                        .sendResetPasswordEmail();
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
