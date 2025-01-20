import 'package:fakahani/core/helpers/extensions/responsive_size_extension.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/features/home/presentation/views/widgets/featured_item_button.dart';
import 'package:fakahani/gen/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg_provider/flutter_svg_provider.dart' as svg;

class FeaturedItem extends StatelessWidget {
  const FeaturedItem({super.key});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(roundedBorderRadius),
      child: SizedBox(
        width: context.width - 32.w,
        child: AspectRatio(
          aspectRatio: 342 / 158,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 0,
                bottom: 0,
                top: 0,
                right: context.width * .1,
                child: Image.asset(
                  const $AssetsImagesGen().fruitTest.path,
                  fit: BoxFit.fitHeight,
                ),
              ),
              Container(
                width: context.width * .5,
                decoration: BoxDecoration(
                    image: DecorationImage(
                  image: svg.Svg(const $AssetsImagesGen().shapeFeatureItem),
                  fit: BoxFit.fill,
                )),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    verticalSpacing(standardVerticalPadding),
                    Text(
                      'عروض العيد',
                      style:
                          TextStyleManager.regular13(context: context).copyWith(
                        color: ColorManager.pureWhite,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'خصم 25%',
                      style: TextStyleManager.bold19(context: context).copyWith(
                        color: ColorManager.pureWhite,
                      ),
                    ),
                    verticalSpacing(7),
                    FeaturedItemButton(
                      text: 'تسوق الان',
                      onPressed: () {},
                    ),
                    verticalSpacing(standardButtonBottomPadding),
                  ],
                ).onlyPadding(rightPadding: standardHorizontalPadding),
              )
            ],
          ),
        ),
      ),
    );
  }
}
