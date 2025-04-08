import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/navigation_extension.dart';
import 'package:fakahani/core/helpers/functions/app_logs.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/routing/routes.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/features/search/presentation/search_view.dart';
import 'package:fakahani/gen/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class CustomSearchTextField extends StatelessWidget {
  const CustomSearchTextField({super.key});

  @override
  Widget build(BuildContext context) {
    return TextField(
      onTap: () {
        context.pushNamed(Routes.searchView);
      },
      // controller: controller,
      readOnly: true,
      keyboardType: TextInputType.text,
      textInputAction: TextInputAction.done,
      decoration: InputDecoration(
        filled: true,
        fillColor: ColorManager.pureWhite,
        hintText: context.localization.look_for,
        hintStyle: TextStyleManager.regular13(context: context).copyWith(
          color: ColorManager.mediumGrey,
        ),
        prefixIcon: CustomIconImage(
          image: const $AssetsImagesGen().searchIcon,
        ),
        suffixIcon: CustomIconImage(
          image: const $AssetsImagesGen().filterIcon,
        ),
        border: buildOutlineBorder(),
        enabledBorder: buildOutlineBorder(),
        focusedBorder: buildOutlineBorder(),
      ),
    );
  }

  OutlineInputBorder buildOutlineBorder() {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(kBorderRadiusRounded).r,
      borderSide: BorderSide(
        width: 1.w,
        color: ColorManager.pureWhite,
      ),
    );
  }
}

class CustomIconImage extends StatelessWidget {
  const CustomIconImage({
    super.key,
    required this.image,
  });
  final String image;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: kSizeSecondaryWidth.w,
      height: kSizeSecondaryHeight.h,
      child: Center(
        child: SvgPicture.asset(
          image,
        ),
      ),
    );
  }
}
