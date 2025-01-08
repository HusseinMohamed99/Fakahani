import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/responsive_size_extension.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:flutter/material.dart';

class TermsOfConditions extends StatelessWidget {
  const TermsOfConditions({super.key});

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: Offset(14, 0),
      child: Row(
        children: [
          Checkbox.adaptive(
            value: false,
            onChanged: (context) {},
          ),
          SizedBox(
            width: context.width - (standardHorizontalPadding * 2) - 69,
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: "${context.localization.you_agree_to} ",
                    style: TextStyleManager.semiBold13(
                      context: context,
                      color: ColorManager.mediumGrey,
                    ),
                  ),
                  TextSpan(
                    text: context.localization.terms_of_service,
                    style: TextStyleManager.semiBold13(
                      context: context,
                      color: ColorManager.mediumGreen,
                    ),
                  ),
                ],
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
