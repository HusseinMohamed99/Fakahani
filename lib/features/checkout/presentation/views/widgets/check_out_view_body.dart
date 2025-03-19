import 'package:fakahani/features/checkout/presentation/views/widgets/active_step_item.dart';
import 'package:fakahani/features/checkout/presentation/views/widgets/check_out_steps.dart';
import 'package:fakahani/features/checkout/presentation/views/widgets/in_active_step_item.dart';
import 'package:flutter/material.dart';

class CheckOutViewBody extends StatelessWidget {
  const CheckOutViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return CheckOutSteps();
  }
}
