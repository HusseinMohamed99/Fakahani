import 'package:fakahani/core/helpers/constants/keys.dart';
import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/navigation_extension.dart';
import 'package:fakahani/core/helpers/extensions/responsive_size_extension.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/networking/cache/caching_helper.dart';
import 'package:fakahani/core/routing/routes.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class PageViewItem extends StatelessWidget {
  const PageViewItem({
    super.key,
    required this.title,
    required this.subTitle,
    required this.image,
    required this.backgroundImage,
    required this.isVisible,
  });
  final String image, backgroundImage, subTitle;
  final Widget title;
  final bool isVisible;
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          SizedBox(
            width: context.width,
            height: context.height * 0.42,
            child: Stack(
              children: [
                Positioned.fill(
                  child: SvgPicture.asset(backgroundImage, fit: BoxFit.fill),
                ),
                Positioned(
                  bottom: 0,
                  left: 29.w,
                  right: 29.w,
                  child: SvgPicture.asset(image),
                ),
                Visibility(
                  visible: isVisible,
                  child: Positioned(
                    top: context.height * 0.03,
                    child: GestureDetector(
                      onTap: () {
                        CachingHelper.setData(
                          SharedPrefKeys.isOnBoarding,
                          true,
                        );
                        context.pushReplacementNamed(Routes.loginView);
                      },
                      child:
                          Text(
                            context.localization.skip,
                            style: TextStyleManager.regular13(
                              context: context,
                              color: ColorManager.mediumGrey,
                            ),
                          ).allPadding(
                            vPadding: kPaddingDefaultHorizontal,
                            hPadding: kPaddingDefaultVertical,
                          ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          verticalSpacing(28),
          title,
          verticalSpacing(kSizeDefaultHeight),
          Text(
            subTitle,
            style: TextStyleManager.semiBold13(context: context),
            textAlign: TextAlign.center,
          ).hPadding(37),
        ],
      ),
    );
  }
}
