import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/features/review/presentation/view/widgets/review_item.dart';
import 'package:flutter/material.dart';

class ReviewListView extends StatelessWidget {
  const ReviewListView({super.key});

  @override
  Widget build(BuildContext context) {
    return SliverList.separated(
      itemBuilder: (context, index) => const ReviewItem(),
      separatorBuilder: (context, index) => verticalSpacing(kSpacingDefault),
      itemCount: 10,
    );
  }
}
