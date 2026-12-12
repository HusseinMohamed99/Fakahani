import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/features/review/presentation/view/widgets/review_item.dart';
import 'package:flutter/material.dart';

class ReviewListView extends StatelessWidget {
  const ReviewListView({super.key, required this.productEntity});
  final ProductEntity productEntity;

  @override
  Widget build(BuildContext context) {
    return SliverList.separated(
      itemBuilder: (context, index) => ReviewItem(
        name: productEntity.visibleReviews[index].name,
        image: productEntity.visibleReviews[index].image,
        ratting: productEntity.visibleReviews[index].ratting,
        date: productEntity.visibleReviews[index].date,
        reviewDescription:
            productEntity.visibleReviews[index].reviewDescription,
        photoUrl: productEntity.visibleReviews[index].photoUrl,
      ),
      separatorBuilder: (context, index) => verticalSpacing(kSpacingDefault),
      itemCount: productEntity.visibleReviews.length,
    );
  }
}
