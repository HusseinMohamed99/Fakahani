import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/entities/review_entity.dart';
import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/functions/app_logs.dart';
import 'package:fakahani/core/helpers/functions/get_user.dart';
import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/logic/products_cubit/products_cubit.dart';
import 'package:fakahani/core/logic/products_cubit/products_state.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/core/widgets/custom_cached_network_image.dart';
import 'package:fakahani/core/widgets/custom_primary_app_bar.dart';
import 'package:fakahani/core/widgets/custom_text_form_field.dart';
import 'package:fakahani/features/review/presentation/view/widgets/comment_widget.dart';
import 'package:fakahani/features/review/presentation/view/widgets/review_list_view.dart';
import 'package:fakahani/gen/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ReviewBodyView extends StatelessWidget {
  const ReviewBodyView({super.key, required this.productEntity});
  final ProductEntity productEntity;

  @override
  Widget build(BuildContext context) {
    final TextEditingController controller = TextEditingController();

    return BlocBuilder<ProductsCubit, ProductsState>(
      builder: (context, state) {
        // ✅ 1. تجميع عدد التقييمات لكل رقم (1 لـ 5)
        final Map<int, int> ratingData = {for (int i = 1; i <= 5; i++) i: 0};

        double totalScore = 0;

        for (final review in productEntity.reviews) {
          final int roundedRating = review.ratting.round(); // لعرض الـ Bar فقط
          if (ratingData.containsKey(roundedRating)) {
            ratingData[roundedRating] = ratingData[roundedRating]! + 1;
          }
          totalScore += review.ratting; // نستخدم القيمة الأصلية لحساب المتوسط
        }

        final int totalReviews = productEntity.reviews.length;

        // ✅ 2. حساب المتوسط بدقة
        final double averageRating =
            totalReviews == 0 ? 0 : totalScore / totalReviews;

        // ✅ 3. حساب نسبة اللي قيموا بـ 4 أو 5

        final int positiveReviews = ratingData[4]! + ratingData[5]!;
        final int percentage =
            totalReviews == 0
                ? 0
                : ((positiveReviews / totalReviews) * 100).round();

        return Column(
          children: [
            CustomPrimaryAppBar(
              title: context.localization.review,
              isTrailing: false,
            ),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(child: verticalSpacing(kSpacingSmaller)),
                  SliverToBoxAdapter(
                    child: CommentWidget(
                      controller: controller,
                      productId: productEntity.id,
                    ),
                  ),
                  SliverToBoxAdapter(child: verticalSpacing(kSpacingDefault)),
                  SliverToBoxAdapter(
                    child: Text(
                      '${productEntity.ratingCount.toString()} مراجعه',
                      style: TextStyleManager.bold13(
                        context: context,
                        color: ColorManager.darkBlack,
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(child: verticalSpacing(kSpacingDefault)),
                  SliverToBoxAdapter(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Row(
                          children: [
                            Text(
                              averageRating.toStringAsFixed(1),
                              style: TextStyleManager.bold13(
                                context: context,
                                color: ColorManager.darkBlack,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.star,
                              color: Colors.amber,
                              size: 20,
                            ),
                          ],
                        ),
                        Column(
                          children: [
                            Text(
                              '$percentage%',
                              style: TextStyleManager.bold13(
                                context: context,
                                color: ColorManager.darkBlack,
                              ),
                            ),
                            Text(
                              'موصى بها',
                              style: TextStyleManager.regular13(
                                context: context,
                                color: ColorManager.darkGrey,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SliverToBoxAdapter(child: verticalSpacing(kSpacingDefault)),
                  SliverToBoxAdapter(
                    child: Column(
                      children: [
                        ...ratingData.entries.toList().reversed.map((entry) {
                          final percentage =
                              totalReviews == 0
                                  ? 0.0
                                  : entry.value / totalReviews;
                          return Row(
                            children: [
                              Text(
                                entry.value.toString(),
                                style: const TextStyle(fontSize: 12),
                              ),
                              horizontalSpacing(12),
                              Expanded(
                                child: LinearProgressIndicator(
                                  value: percentage,
                                  color: Colors.orange,
                                  backgroundColor: Colors.grey.shade300,
                                ),
                              ),
                              horizontalSpacing(12),
                              Text(
                                entry.key.toString(),
                                style: const TextStyle(fontSize: 14),
                              ),
                            ],
                          );
                        }),
                      ],
                    ),
                  ),
                  SliverToBoxAdapter(child: verticalSpacing(kSpacingDefault)),
                  ReviewListView(productEntity: productEntity),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
