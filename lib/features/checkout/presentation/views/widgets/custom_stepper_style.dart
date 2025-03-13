import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class StepperStyle extends StatelessWidget {
  const StepperStyle({super.key, required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24.w,
      height: 24.h,
      decoration: const BoxDecoration(
        color: ColorManager.primaryGreen,
        shape: BoxShape.circle,
      ),
      child: Center(child: Icon(icon, color: Colors.white, size: 16.sp)),
    );
  }
}
