import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/helpers/constants/constants.dart';
import 'package:fakahani/core/helpers/extensions/responsive_size_extension.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/core/widgets/custom_cached_network_image.dart';
import 'package:fakahani/core/widgets/product_labels.dart' show isArabicLocale;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class OurProductsHorizontalListView extends StatelessWidget {
  const OurProductsHorizontalListView({super.key, required this.productEntity});
  final ProductEntity productEntity;
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 64.w,
          height: context.height * 0.13,
          alignment: Alignment.center,
          margin: EdgeInsets.symmetric(horizontal: kPaddingSmallHorizontal.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 64,
                height: 64,
                alignment: Alignment.center,
                decoration: ShapeDecoration(
                  color: context.colors.primaryContainer,
                  shape: const OvalBorder(),
                ),
                child: CustomCachedNetworkImageWidget(
                  imageURL: productEntity.imageURL,
                  width: 41.w,
                  height: 38.h,
                  fit: BoxFit.fitHeight,
                ),
              ),
              const Spacer(),
              Text(
                productEntity.nameFor(isArabic: isArabicLocale(context)),
                textAlign: TextAlign.center,
                maxLines: 2,
                style: TextStyleManager.semiBold13(
                  context: context,
                ).copyWith(color: context.colors.onSurface),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
