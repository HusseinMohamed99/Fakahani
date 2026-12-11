import 'package:flutter/material.dart';

/// Inherits reading direction so the first choice starts at the leading edge.
class ScrollableChoiceRow extends StatelessWidget {
  const ScrollableChoiceRow({
    super.key,
    required this.children,
    required this.spacing,
  });

  final List<Widget> children;
  final double spacing;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    primary: false,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: spacing,
      children: children,
    ),
  );
}
