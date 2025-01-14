import 'package:fakahani/core/helpers/constants/platforms.dart';
import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/features/auth/presentations/signin/widgets/custom_social_button.dart';
import 'package:fakahani/gen/assets.gen.dart';
import 'package:flutter/material.dart';

class SocialAccountWidget extends StatelessWidget {
  const SocialAccountWidget({
    super.key,
    required this.signInWithGoogle,
  });
  final void Function() signInWithGoogle;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: standardVerticalPadding,
      children: [
        CustomSocialButton(
          icon: $AssetsImagesGen().googleIcons,
          title: context.localization.continue_with_google,
          onPressed: signInWithGoogle,
        ),
        if (isIOS)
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
    );
  }
}
