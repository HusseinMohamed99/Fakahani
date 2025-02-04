import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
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
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        CustomCachedNetworkImageWidget(
          imageURL:
              'https://i5.walmartimages.com/seo/Fresh-Banana-Fruit-Each_5939a6fa-a0d6-431c-88c6-b4f21608e4be.f7cd0cc487761d74c69b7731493c1581.jpeg',
          width: 64.w,
          height: 64.h,
        ),
        const Spacer(),
        const Text(
          'افوكادو',
          textAlign: TextAlign.right,
          style: TextStyle(
            color: Color(0xFF0C0D0D),
            fontSize: 13,
            fontFamily: 'Cairo',
            fontWeight: FontWeight.w600,
            height: 1.70,
          ),
        ),
      ],
    ).onlyPadding(
      leftPadding: kPaddingSmallHorizontal.w,
    );
  }
}
