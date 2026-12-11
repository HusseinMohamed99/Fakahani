import 'package:fakahani/features/checkout/presentation/views/widgets/active_step_item.dart';
import 'package:fakahani/features/checkout/presentation/views/widgets/in_active_step_item.dart';
import 'package:flutter/material.dart';

class StepItem extends StatelessWidget {
  const StepItem({
    super.key,
    required this.isActive,
    required this.index,
    required this.text,
  });
  final bool isActive;
  final String index, text;

  @override
  Widget build(BuildContext context) {
    return AnimatedCrossFade(
      duration: const Duration(milliseconds: 300),
      firstChild: InActiveStepItem(index: index, text: text),
      secondChild: ActiveStepItem(text: text),
      crossFadeState: isActive
          ? CrossFadeState.showSecond
          : CrossFadeState.showFirst,
    );
  }
}
