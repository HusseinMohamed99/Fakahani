import 'package:fakahani/core/helpers/extensions/responsive_size_extension.dart';
import 'package:flutter/material.dart';

class RevisionPaymentWidget extends StatelessWidget {
  const RevisionPaymentWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.red,
      height: 100,
      width: context.width,
      alignment: Alignment.center,
      child: const Text(
        'Review Payment Widgets',
        style: TextStyle(fontSize: 20, color: Colors.white),
      ),
    );
  }
}
