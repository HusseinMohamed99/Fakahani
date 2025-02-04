import 'package:fakahani/core/helpers/constants/constants.dart';
import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/core/widgets/custom_cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class OurProductsHorizontalListView extends StatelessWidget {
  const OurProductsHorizontalListView({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 64.w,
          height: 89.h,
          alignment: Alignment.center,
          margin: EdgeInsets.symmetric(
            horizontal: kPaddingSmallHorizontal.w,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 64,
                height: 64,
                alignment: Alignment.center,
                decoration: const ShapeDecoration(
                  color: ColorManager.lighterBlue,
                  shape: OvalBorder(),
                ),
                child: CustomCachedNetworkImageWidget(
                  imageURL: Constants.imageTestUrl,
                  width: 41.w,
                  height: 38.h,
                  fit: BoxFit.cover,
                ),
              ),
              verticalSpacing(kPaddingSmallerVertical),
              Text(
                'موز',
                textAlign: TextAlign.center,
                style: TextStyleManager.semiBold13(context: context).copyWith(
                  color: ColorManager.darkBlack,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
