import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/navigation_extension.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/features/best_selling/presentation/views/widgets/best_selling_view_body.dart';
import 'package:fakahani/gen/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class BestSellingView extends StatelessWidget {
  const BestSellingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      // appBar: customAppBar(
      //   context,
      //   title: context.localization.best_selling,
      //   isAction: true,
      // ),
      body: SafeArea(
        child: BestSellingViewBody(),
      ),
    );
  }
}

class CustomAppBar extends StatelessWidget {
  const CustomAppBar({super.key});
  final bool isLeading = true;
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
      leading: isLeading
          ? GestureDetector(
              onTap: () {
                context.pop();
              },
              child: Icon(
                Icons.arrow_back_ios_new,
                color: ColorManager.pureBlack,
                size: kIconSizeDefault.sp,
              ),
            )
          : null,
      title: Center(
        child: Text(
          context.localization.best_selling,
          textAlign: TextAlign.right,
          style: TextStyleManager.bold19(context: context),
        ),
      ),
    );
  }
}
