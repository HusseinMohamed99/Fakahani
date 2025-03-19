import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/features/checkout/presentation/views/widgets/step_item.dart';
import 'package:flutter/material.dart';

class CheckOutSteps extends StatelessWidget {
  const CheckOutSteps({
    super.key,
    required this.currentStepPage,
    required this.pageController,
  });
  final int currentStepPage;
  final PageController pageController;
  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(getSteps(context).length, (index) {
        return Expanded(
          child: GestureDetector(
            onTap: () {
              pageController.animateToPage(
                index,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeIn,
              );
            },
            child: StepItem(
              text: getSteps(context)[index],
              isActive: index <= currentStepPage,
              index: (index + 1).toString(),
            ),
          ),
        );
      }),
    );
  }
}

List<String> getSteps(BuildContext context) {
  return [
    context.localization.shipping,
    context.localization.address,
    context.localization.payment,
  ];
}
