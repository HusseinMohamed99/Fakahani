import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/features/on_boarding/presentation/views/widgets/build_page_view_item.dart';
import 'package:fakahani/gen/assets.gen.dart';
import 'package:flutter/material.dart';

class OnBoardingPageView extends StatelessWidget {
  const OnBoardingPageView({super.key});

  @override
  Widget build(BuildContext context) {
    return PageView(
      children: [
        PageViewItemWidget(
          titleParts: [
            TitlePart(text: "${context.localization.welcome_to} "),
            TitlePart(
                text: context.localization.fak, color: ColorManager.green),
            TitlePart(
                text: context.localization.hani, color: ColorManager.orange),
          ],
          subTitle: context.localization.page_view_subTitle1,
          image: $AssetsImagesGen().pageView1Image,
          backgroundImage: $AssetsImagesGen().pageView1BackgroundImage,
        ),
        PageViewItemWidget(
          titleParts: [
            TitlePart(text: context.localization.search),
            TitlePart(text: " ${context.localization.shopping} "),
          ],
          subTitle: context.localization.page_view_subTitle2,
          image: $AssetsImagesGen().pageView2Image,
          backgroundImage: $AssetsImagesGen().pageView2BackgroundImage,
        )
      ],
    );
  }
}
