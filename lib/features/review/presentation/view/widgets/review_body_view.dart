import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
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
    return BlocBuilder<ProductsCubit, ProductsState>(
      builder: (context, state) {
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
                  const SliverToBoxAdapter(child: CommentWidget()),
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
