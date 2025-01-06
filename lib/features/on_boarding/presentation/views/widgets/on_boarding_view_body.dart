import 'package:dots_indicator/dots_indicator.dart';
import 'package:fakhani/core/helpers/extensions/localization_extension.dart';
import 'package:fakhani/core/helpers/extensions/responsive_size_extension.dart';
import 'package:fakhani/core/helpers/extensions/widget_extension.dart';
import 'package:fakhani/core/helpers/responsive/spacing.dart';
import 'package:fakhani/core/theming/color_manager/color_manager.dart';
import 'package:fakhani/core/widgets/custom_button.dart';
import 'package:fakhani/features/on_boarding/presentation/views/widgets/on_boarding_page_view.dart';
import 'package:flutter/material.dart';

class OnBoardingViewBody extends StatelessWidget {
  const OnBoardingViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: OnBoardingPageView(),
        ),
        DotsIndicator(
          dotsCount: 2,
          decorator: DotsDecorator(
            activeSize: Size(11, 11),
            activeColor: ColorManager.green,
            size: Size(9, 9),
            color: ColorManager.lightGreen,
          ),
        ),
        verticalSpacing(29),
        CustomButton(
          text: context.localization.start_now,
          onPressed: () {},
        ).hPadding(16),
        verticalSpacing(context.height * 0.05),
      ],
    );
  }
}
