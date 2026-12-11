import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/features/on_boarding/presentation/views/widgets/build_page_view_item.dart';
import 'package:fakahani/gen/assets.gen.dart';
import 'package:flutter/material.dart';

class OnBoardingPageView extends StatelessWidget {
  const OnBoardingPageView({super.key, required this.pageController});
  final PageController pageController;

  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    return PageView(
      controller: pageController,
      children: [
        PageViewItemWidget(
          titleParts: [
            TitlePart(text: ar ? 'أهلاً بيك في ' : 'Welcome to '),
            TitlePart(
              text: ar ? 'فاكهاني' : 'Fakahani',
              color: ColorManager.magenta,
            ),
          ],
          subTitle: ar
              ? 'من أول مانجا في الموسم لآخر حبة توت، اختار فاكهتك وإحنا نوصّلها لبابك.'
              : 'From the first mangoes of the season to the last berry in the basket, pick your favourites for delivery.',
          image: const $AssetsImagesGen().pageView1Image,
          backgroundImage: const $AssetsImagesGen().pageView1BackgroundImage,
          isVisible: true,
        ),
        PageViewItemWidget(
          titleParts: [
            TitlePart(text: ar ? 'هتاكلها إمتى؟' : 'When’s your first bite?'),
          ],
          subTitle: ar
              ? 'مستعجل على أول قضمة؟ اختارها جاهزة للأكل أو سيبها تستوي عندك في البيت.'
              : 'Choose ready-to-eat fruit for today or let it ripen at home for later this week.',
          image: const $AssetsImagesGen().pageView2Image,
          backgroundImage: const $AssetsImagesGen().pageView2BackgroundImage,
          isVisible: false,
        ),
      ],
    );
  }
}
