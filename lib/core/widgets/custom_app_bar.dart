import 'package:fakahani/core/helpers/extensions/navigation_extension.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/gen/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

AppBar customAppBar(
  BuildContext context, {
  VoidCallback? onBackPress,
  required String title,
  bool isAction = false,
  bool isLeading = true,
}) {
  return AppBar(
    backgroundColor: ColorManager.pureWhite,
    elevation: 0,
    centerTitle: true,
    leading: isLeading
        ? GestureDetector(
            onTap: onBackPress ??
                () {
                  context.pop();
                },
            child: Icon(
              Icons.arrow_back_ios_new,
              color: ColorManager.pureBlack,
              size: kIconSizeDefault.sp,
            ),
          )
        : null,
    title: Text(
      title,
      textAlign: TextAlign.center,
      style: TextStyleManager.bold19(context: context),
    ),
    actions: isAction
        ? [
            GestureDetector(
              onTap: () {
                context.pop();
              },
              child: Container(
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
            ),
          ]
        : null,
  );
}
