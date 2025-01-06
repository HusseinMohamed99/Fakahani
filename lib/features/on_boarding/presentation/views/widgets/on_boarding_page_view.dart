import 'package:fakhani/core/helpers/extensions/localization_extension.dart';
import 'package:fakhani/core/theming/color_manager/color_manager.dart';
import 'package:fakhani/core/theming/style_manager/text_style.dart';
import 'package:fakhani/features/on_boarding/presentation/views/widgets/page_view_item.dart';
import 'package:fakhani/gen/assets.gen.dart';
import 'package:flutter/material.dart';

class OnBoardingPageView extends StatelessWidget {
  const OnBoardingPageView({super.key});

  @override
  Widget build(BuildContext context) {
    return PageView(
      children: [
        PageViewItem(
          title: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: context.localization.welcome_to,
                  style: StyleManager.onBoardingTitleStyle(
                    context: context,
                  ),
                ),
                TextSpan(
                  text: " ${context.localization.fak}",
                  style: StyleManager.onBoardingTitleStyle(
                    context: context,
                    color: ColorManager.green,
                  ),
                ),
                TextSpan(
                  text: context.localization.hani,
                  style: StyleManager.onBoardingTitleStyle(
                    context: context,
                    color: ColorManager.orange,
                  ),
                ),
              ],
            ),
            textAlign: TextAlign.center,
          ),
          subTitle: context.localization.page_view_subTitle1,
          image: $AssetsImagesGen().pageView1Image,
          backgroundImage: $AssetsImagesGen().pageView1BackgroundImage,
        ),
        PageViewItem(
          title: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: context.localization.search,
                  style: StyleManager.onBoardingTitleStyle(
                    context: context,
                  ),
                ),
                TextSpan(
                  text: " ${context.localization.shopping}",
                  style: StyleManager.onBoardingTitleStyle(
                    context: context,
                  ),
                ),
              ],
            ),
            textAlign: TextAlign.center,
          ),
          subTitle: context.localization.page_view_subTitle2,
          image: $AssetsImagesGen().pageView2Image,
          backgroundImage: $AssetsImagesGen().pageView2BackgroundImage,
        ),
      ],
    );
  }
}
