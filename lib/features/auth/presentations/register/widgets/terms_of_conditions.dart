import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/features/auth/presentations/register/widgets/custom_check_box.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TermsOfConditions extends StatefulWidget {
  const TermsOfConditions({super.key, required this.onTermsAccepted});
  final ValueChanged<bool> onTermsAccepted;
  @override
  State<TermsOfConditions> createState() => _TermsOfConditionsState();
}

class _TermsOfConditionsState extends State<TermsOfConditions> {
  bool isTermsAccepted = false;
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CustomCheckBox(
          isChecked: isTermsAccepted,
          onChecked: (value) {
            isTermsAccepted = value;
            widget.onTermsAccepted(value);
            setState(() {});
          },
        ),
        horizontalSpacing(16.w),
        Expanded(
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
                  recognizer: TapGestureRecognizer()..onTap = () {},
                ),
              ],
            ),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }
}
