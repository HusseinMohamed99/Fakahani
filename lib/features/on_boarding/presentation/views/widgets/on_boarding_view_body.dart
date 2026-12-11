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
import 'package:fakahani/core/preferences/app_preferences_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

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
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    return SafeArea(
      child: Column(
        children: [
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton.icon(
              onPressed: () => context.read<AppPreferencesCubit>().setLocale(
                Locale(arabic ? 'en' : 'ar'),
              ),
              icon: const Icon(Icons.language),
              label: Text(arabic ? 'English' : 'العربية'),
            ),
          ),
          Expanded(child: OnBoardingPageView(pageController: pageController)),
          DotsIndicator(
            dotsCount: 2,
            position: currentPage.toDouble(),
            decorator: DotsDecorator(
              activeSize: const Size(11, 11),
              activeColor: ColorManager.primaryGreen,
              size: const Size(9, 9),
              color: ColorManager.mediumGrey,
            ),
          ),
          verticalSpacing(20),
          CustomButton(
            text: currentPage == 0
                ? context.localization.next
                : context.localization.start_now,
            onPressed: () {
              if (currentPage == 0) {
                pageController.nextPage(
                  duration: const Duration(milliseconds: 320),
                  curve: Curves.easeOutCubic,
                );
                return;
              }
              CachingHelper.setData(SharedPrefKeys.isOnBoarding, true);
              context.pushReplacementNamed(Routes.loginView);
            },
          ).hPadding(kPaddingDefaultHorizontal),
          verticalSpacing(kSizeDefaultHeight),
        ],
      ),
    );
  }
}
