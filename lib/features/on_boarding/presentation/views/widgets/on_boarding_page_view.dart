import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/features/on_boarding/presentation/views/widgets/build_page_view_item.dart';
import 'package:fakahani/gen/assets.gen.dart';
import 'package:flutter/material.dart';

class OnBoardingPageView extends StatelessWidget {
  const OnBoardingPageView({super.key, required this.pageController});
  final PageController pageController;

  @override
  Widget build(BuildContext context) {
    return PageView(
      controller: pageController,
      children: [
        PageViewItemWidget(
          titleParts: [
            TitlePart(text: '${context.localization.welcome_to} '),
            TitlePart(
              text: context.localization.fak,
              color: ColorManager.primaryGreen,
            ),
            TitlePart(
              text: context.localization.hani,
              color: ColorManager.vibrantOrange,
            ),
          ],
          subTitle: context.localization.page_view_subTitle1,
          image: const $AssetsImagesGen().pageView1Image,
          backgroundImage: const $AssetsImagesGen().pageView1BackgroundImage,
          isVisible: true,
        ),
        PageViewItemWidget(
          titleParts: [
            TitlePart(text: context.localization.search),
            TitlePart(text: ' ${context.localization.shopping} '),
          ],
          subTitle: context.localization.page_view_subTitle2,
          image: const $AssetsImagesGen().pageView2Image,
          backgroundImage: const $AssetsImagesGen().pageView2BackgroundImage,
          isVisible: false,
        ),
      ],
    );
  }
}
