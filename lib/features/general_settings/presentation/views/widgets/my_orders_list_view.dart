import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/features/general_settings/presentation/views/widgets/my_order_item.dart';
import 'package:flutter/material.dart';

class MyOrdersListView extends StatelessWidget {
  const MyOrdersListView({super.key});

  @override
  Widget build(BuildContext context) {
    return SliverList.separated(
      itemBuilder: (context, index) => const MyOrderItem(),
      separatorBuilder: (context, index) => verticalSpacing(kSpacingSmall),
      itemCount: 10,
    );
  }
}
