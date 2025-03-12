import 'package:fakahani/core/helpers/extensions/navigation_extension.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/routing/routes.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/gen/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class CustomNotificationsWidgets extends StatelessWidget {
  const CustomNotificationsWidgets({super.key,  this.isNotifications = true});
  final bool isNotifications;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (isNotifications) {
          context.pushNamed(Routes.notificationView);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: kPaddingMediumHorizontal,
          vertical: kPaddingMediumVertical,
        ),
        decoration: const ShapeDecoration(
          color: ColorManager.notificationShape,
          shape: OvalBorder(),
        ),
        child: SvgPicture.asset(
          const $AssetsImagesGen().notificationIcon,
          width: kSizeDefaultWidth.w,
          height: kSizeDefaultHeight.h,
        ),
      ),
    );
  }
}
