import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/value_manager/padding.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LoginViewBody extends StatelessWidget {
  const LoginViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: TextFormField(
            decoration: InputDecoration(
              filled: true,
              fillColor: ColorManager.secondaryWhite,
              hintText: 'البريد الإلكتروني',
              hintStyle: TextStyleManager.bold13(context: context),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 20.w,
                vertical: 15.h,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(4).r,
                borderSide: BorderSide(
                  width: 1.w,
                  color: ColorManager.offWhite,
                ),
              ),
            ),
          ),
        ),
      ],
    ).hPadding(standardHorizontalPadding);
  }
}
