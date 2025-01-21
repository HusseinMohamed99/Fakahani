import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/gen/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class CustomHomeAppBar extends StatelessWidget {
  const CustomHomeAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      trailing: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: kPaddingMediumHorizontal,
          vertical: kPaddingMediumVertical,
        ),
        decoration: const ShapeDecoration(
          color: Color(0xFFEEF8ED),
          shape: OvalBorder(),
        ),
        child: SvgPicture.asset(
          const $AssetsImagesGen().notificationIcon,
          width: kSizeDefaultWidth.w,
          height: kSizeDefaultHeight.h,
        ),
      ),
      leading: Image.asset(const $AssetsImagesGen().profileImage.path),
      title: Text(
        context.localization.good_morning,
        textAlign: TextAlign.right,
        style: TextStyleManager.regular16(context: context).copyWith(
          color: ColorManager.mediumGrey,
        ),
      ),
      subtitle: Text(
        'أحمد محمد',
        textAlign: TextAlign.right,
        style: TextStyleManager.bold16(context: context).copyWith(
          color: ColorManager.darkBlack,
        ),
      ),
    );
  }
}
