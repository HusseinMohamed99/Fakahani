import 'package:fakahani/core/helpers/extensions/responsive_size_extension.dart';
import 'package:flutter/material.dart';

class AddressWidget extends StatelessWidget {
  const AddressWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.yellow,
      height: 100,
      width: context.width,
      alignment: Alignment.center,
      child: const Text(
        'Address Widgets',
        style: TextStyle(fontSize: 20, color: Colors.white),
      ),
    );
  }
}
