import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/widgets/custom_primary_app_bar.dart';
import 'package:flutter/material.dart';

class StatusPaymentView extends StatelessWidget {
  const StatusPaymentView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: SafeArea(child: StatusPaymentBody()));
  }
}

class StatusPaymentBody extends StatelessWidget {
  const StatusPaymentBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CustomPrimaryAppBar(title: context.localization.payment,isTrailing: false,isLeading: false,),
        

      ],
    );
  }
}
