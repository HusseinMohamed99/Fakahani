import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/responsive_size_extension.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CartHeader extends StatelessWidget {
  const CartHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: context.width,
      height: 41.h,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 10),
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(color: ColorManager.lighterGreen),
      child: RichText(
        text: TextSpan(
          text: context.localization.you_have,
          style: TextStyleManager.regular13(context: context).copyWith(
            color: ColorManager.primaryGreen,
          ),
          children: [
            TextSpan(
              text: ' 3 ${context.localization.products_item}',
              style: TextStyleManager.regular13(context: context).copyWith(
                color: ColorManager.primaryGreen,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
