import 'package:fakahani/core/helpers/extensions/responsive_size_extension.dart';
import 'package:flutter/material.dart';

class PaymentWidget extends StatelessWidget {
  const PaymentWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.green,
      height: 100,
      width: context.width,
      alignment: Alignment.center,
      child: const Text(
        'Payment Widgets',
        style: TextStyle(fontSize: 20, color: Colors.white),
      ),
    );
  }
}
