import 'package:fakahani/core/helpers/extensions/responsive_size_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class InactiveNavigationItem extends StatelessWidget {
  const InactiveNavigationItem({super.key, required this.icon});
  final String icon;
  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      color: Colors.transparent,
      width: context.width,
      height: context.height,
      child: SvgPicture.asset(icon),
    );
  }
}
