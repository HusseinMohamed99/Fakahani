import 'package:fakhani/core/helpers/extensions/localization_extension.dart';
import 'package:fakhani/core/helpers/extensions/responsive_size_extension.dart';
import 'package:fakhani/core/helpers/extensions/widget_extension.dart';
import 'package:fakhani/core/helpers/responsive/spacing.dart';
import 'package:fakhani/core/theming/style_manager/text_style.dart';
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
  });
  final String image, backgroundImage, subTitle;
  final Widget title;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: context.width,
          height: context.height * 0.5,
          child: Stack(
            children: [
              Positioned.fill(
                child: SvgPicture.asset(
                  backgroundImage,
                  fit: BoxFit.fill,
                ),
              ),
              Positioned(
                bottom: 0,
                left: 29.w,
                right: 29.w,
                child: SvgPicture.asset(
                  image,
                ),
              ),
              Positioned(
                top: context.height * 0.05,
                child: GestureDetector(
                  onTap: () {},
                  child: Text(
                    context.localization.skip,
                  ).allPadding(
                    vPadding: 16,
                    hPadding: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
        verticalSpacing(64),
        Column(
          children: [
            title,
            verticalSpacing(24),
            Text(
              subTitle,
              style: StyleManager.onBoardingSubTitleStyle(context: context),
              textAlign: TextAlign.center,
            ),
          ],
        ).hPadding(24),
      ],
    );
  }
}
