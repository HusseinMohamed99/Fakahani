import 'package:dots_indicator/dots_indicator.dart';
import 'package:fakahani/core/helpers/constants/keys.dart';
import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/navigation_extension.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/networking/cache/caching_helper.dart';
import 'package:fakahani/core/routing/routes.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/widgets/custom_button.dart';
import 'package:fakahani/features/on_boarding/presentation/views/widgets/on_boarding_page_view.dart';
import 'package:flutter/material.dart';

class OnBoardingViewBody extends StatefulWidget {
  const OnBoardingViewBody({super.key});

  @override
  State<OnBoardingViewBody> createState() => _OnBoardingViewBodyState();
}

class _OnBoardingViewBodyState extends State<OnBoardingViewBody> {
  var currentPage = 0;
  late PageController pageController;
  @override
  void initState() {
    pageController = PageController();
    pageController.addListener(() {
      currentPage = pageController.page!.round();
      setState(() {});
    });
    super.initState();
  }

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: OnBoardingPageView(
            pageController: pageController,
          ),
        ),
        DotsIndicator(
          dotsCount: 2,
          decorator: DotsDecorator(
            activeSize: const Size(11, 11),
            activeColor: ColorManager.primaryGreen,
            size: currentPage == 1 ? const Size(11, 11) : const Size(9, 9),
            color: currentPage == 1
                ? ColorManager.primaryGreen
                : ColorManager.mediumGrey,
          ),
        ),
        verticalSpacing(29),
        Visibility(
          visible: currentPage == 1 ? true : false,
          maintainSize: true,
          maintainAnimation: true,
          maintainState: true,
          child: CustomButton(
            text: context.localization.start_now,
            onPressed: () {
              CachingHelper.setData(SharedPrefKeys.isOnBoarding, true);
              context.pushReplacementNamed(Routes.loginView);
            },
          ).hPadding(kPaddingStandardHorizontal),
        ),
        verticalSpacing(kSizeDefaultHeight),
      ],
    );
  }
}
