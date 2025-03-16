import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/core/widgets/custom_cached_network_image.dart';
import 'package:fakahani/core/widgets/custom_primary_app_bar.dart';
import 'package:fakahani/core/widgets/custom_text_form_field.dart';
import 'package:fakahani/gen/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ReviewBodyView extends StatelessWidget {
  const ReviewBodyView({super.key});

  @override
  Widget build(BuildContext context) {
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
                  '324 مراجعه',
                  style: TextStyleManager.bold13(
                    context: context,
                    color: ColorManager.darkBlack,
                  ),
                ),
              ),
              SliverToBoxAdapter(child: verticalSpacing(kSpacingSmall)),
              SliverToBoxAdapter(
                child: Container(
                  decoration: const BoxDecoration(
                    color: ColorManager.cardBackgroundColor,
                  ),
                  width: 342,
                  height: 200,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: 8,
                    children: [
                      Text(
                        'الملخص',
                        style: TextStyleManager.semiBold16(
                          context: context,
                          color: ColorManager.darkBlack,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(child: verticalSpacing(kSpacingDefault)),
            const ReviewListView(),
            ],
          ),
        ),
      ],
    );
  }
}

class CommentWidget extends StatelessWidget {
  const CommentWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomTextFormField(
      hintText: 'اكتب التعليق..',
      controller: TextEditingController(),
      prefixIcon: CustomCachedNetworkImageWidget(
        imageURL: '',
        width: 50.w,
        height: 50.h,
        fit: BoxFit.fitHeight,
      ),
    );
  }
}

class ReviewItem extends StatelessWidget {
  const ReviewItem({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'Eslam Mousa',
                  style: TextStyleManager.semiBold16(
                    context: context,
                    color: ColorManager.darkBlack,
                  ),
                ),
                Text(
                  '25/06/2020',
                  style: TextStyleManager.regular13(
                    context: context,
                    color: ColorManager.mediumGrey,
                  ),
                ),
              ],
            ),
            horizontalSpacing(kSpacingDefault),
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                Container(
                  width: 51.45,
                  height: 50.76,
                  decoration: ShapeDecoration(
                    image: DecorationImage(
                      image: AssetImage(Assets.images.imageAvatr.path),
                      fit: BoxFit.cover,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(113.95),
                    ),
                  ),
                ),
                Container(
                  width: 20.w,
                  height: 22.h,
                  decoration: BoxDecoration(
                    color: const Color(0xffFFC529),
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0xffFFC529),
                        blurRadius: 8,
                        offset: Offset(0, 6),
                      ),
                    ],
                  ),

                  child: Text(
                    '5.0',
                    textAlign: TextAlign.center,
                    style: TextStyleManager.semiBold11(
                      context: context,
                      color: ColorManager.pureWhite,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        verticalSpacing(kSpacingDefault),
        Text(
          'هناك حقيقة مثبتة منذ زمن طويل وهي أن المحتوى المقروء لصفحة ما سيلهي القارئ عن التركيز على الشكل الخارجي للنص أو شكل توضع الفقرات في الصفحة التي يقرأها',
          style: TextStyleManager.regular13(
            context: context,
            color: ColorManager.mediumGrey,
          ),
        ),
      ],
    );
  }
}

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