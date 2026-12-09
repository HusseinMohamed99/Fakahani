import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/core/widgets/custom_cached_network_image.dart';
import 'package:fakahani/gen/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ReviewItem extends StatelessWidget {
  const ReviewItem({
    super.key,
    required this.name,
    required this.image,
    required this.ratting,
    required this.date,
    required this.reviewDescription,
    this.photoUrl,
  });
  final String name;
  final String image;
  final num ratting;
  final String date;
  final String reviewDescription;

  /// Additive optional review photo, shown when present.
  final String? photoUrl;
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  name,
                  style: TextStyleManager.semiBold16(
                    context: context,
                    color: ColorManager.darkBlack,
                  ),
                ),
                Text(
                  date,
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
                CustomCachedNetworkImageWidget(
                  imageURL: image,
                  width: 51.45,
                  height: 50.76,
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
                    ratting.toString(),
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
          reviewDescription,
          textAlign: TextAlign.start,
          style: TextStyleManager.regular13(
            context: context,
            color: ColorManager.mediumGrey,
          ),
        ),
        if (photoUrl != null) ...[
          verticalSpacing(kSpacingDefault),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: CustomCachedNetworkImageWidget(
              imageURL: photoUrl,
              width: double.infinity,
              height: 160,
            ),
          ),
        ],
      ],
    );
  }
}
