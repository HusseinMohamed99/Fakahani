import 'package:fakahani/core/helpers/extensions/responsive_size_extension.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class FeaturedItemButton extends StatelessWidget {
  const FeaturedItemButton({
    super.key,
    required this.text,
    required this.onPressed,
  });
  final String text;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: context.width * .35,
      height: kButtonHeightSecondary.h,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: ColorManager.pureWhite,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(kBorderRadiusRounded).r,
          ),
        ),
        onPressed: onPressed,
        child: FittedBox(
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyleManager.bold13(
              context: context,
            ).copyWith(color: ColorManager.primaryGreen),
          ).hPadding(kPaddingTextButton),
        ),
      ),
    );
  }
}
