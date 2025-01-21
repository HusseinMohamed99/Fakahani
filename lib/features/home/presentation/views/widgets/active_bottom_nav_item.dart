import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class BottomNavItemActive extends StatelessWidget {
  const BottomNavItemActive({super.key, required this.icon});
  final String icon;
  @override
  Widget build(BuildContext context) {
    return Expanded(child: SvgPicture.asset(icon));
  }
}
