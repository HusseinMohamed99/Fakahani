import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomActionButton extends StatelessWidget {
  const CustomActionButton({
    super.key,
    required this.icon,
    required this.onPressed,
  });
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      style: IconButton.styleFrom(
        backgroundColor: ColorManager.primaryGreen,
        shape: const CircleBorder(),
      ),
      onPressed: onPressed,
      icon: Icon(
        icon,
        color: ColorManager.pureWhite,
        size: kIconSizeDefault.sp,
      ),
    );
  }
}
