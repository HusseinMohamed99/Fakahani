// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:fakahani/core/helpers/constants/platforms.dart';
import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/features/auth/presentations/signin/widgets/custom_social_button.dart';
import 'package:fakahani/gen/assets.gen.dart';
import 'package:flutter/material.dart';

class SocialAccountWidget extends StatelessWidget {
  const SocialAccountWidget({
    super.key,
    required this.signInWithApple,
    required this.signInWithGoogle,
    required this.signInWithFacebook,
  });
  final void Function() signInWithGoogle, signInWithFacebook, signInWithApple;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: kPaddingDefaultVertical,
      children: [
        CustomSocialButton(
          icon: const $AssetsImagesGen().googleIcons,
          title: context.localization.continue_with_google,
          onPressed: signInWithGoogle,
        ),
        if (isIOS)
          CustomSocialButton(
            icon: const $AssetsImagesGen().appleIcons,
            title: context.localization.continue_with_apple,
            onPressed: signInWithApple,
          ),
        CustomSocialButton(
          icon: const $AssetsImagesGen().facebookIcons,
          title: context.localization.continue_with_facebook,
          onPressed: signInWithFacebook,
        ),
      ],
    );
  }
}
