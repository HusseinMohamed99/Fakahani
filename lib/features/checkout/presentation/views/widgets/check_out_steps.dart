import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/features/checkout/presentation/views/widgets/active_step_item.dart';
import 'package:flutter/material.dart';

class CheckOutSteps extends StatelessWidget {
  const CheckOutSteps({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(getSteps(context).length, (index) {
        return Expanded(child: ActiveStepItem(text: getSteps(context)[index]));
      }),
    );
  }

  List<String> getSteps(BuildContext context) {
    return [
      context.localization.shipping,
      context.localization.address,
      context.localization.payment,
      context.localization.revision,
    ];
  }
}
