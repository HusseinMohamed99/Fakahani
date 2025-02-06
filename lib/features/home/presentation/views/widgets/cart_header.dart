import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CartHeader extends StatelessWidget {
  const CartHeader({super.key, required this.itemCount});
  final num itemCount;
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 41.h,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 91, vertical: 10),
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(color: ColorManager.lighterGreen),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            context.localization.you_have,
            style: TextStyleManager.regular13(context: context).copyWith(
              color: ColorManager.primaryGreen,
            ),
          ),
          Text(
            ' $itemCount ${context.localization.products_item}',
            style: TextStyleManager.regular13(context: context).copyWith(
              color: ColorManager.primaryGreen,
            ),
          ),
        ],
      ),
    );
  }
}
