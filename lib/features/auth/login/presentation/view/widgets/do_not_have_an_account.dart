import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/navigation_extension.dart';
import 'package:fakahani/core/routing/routes.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

class DoNotHaveAnAccountWidget extends StatelessWidget {
  const DoNotHaveAnAccountWidget({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Text.rich(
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
            recognizer: TapGestureRecognizer()
              ..onTap = () {
                context.pushNamed(Routes.registerView);
              },
          ),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}
