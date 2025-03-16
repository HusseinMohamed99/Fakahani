import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/gen/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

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
