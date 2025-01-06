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
          title: Row(
            children: [
              Text(
                'مرحبًا بك في',
              ),
              Text(
                'Fruit',
              ),
              Text(
                'HUB',
              ),
            ],
          ),
          subTitle:
              'اكتشف تجربة تسوق فريدة مع FruitHUB. استكشف مجموعتنا الواسعة من الفواكه الطازجة الممتازة واحصل على أفضل العروض والجودة العالية.',
          image: $AssetsImagesGen().pageView1Image,
          backgroundImage: $AssetsImagesGen().pageView1BackgroundImage,
        ),
      ],
    );
  }
}
