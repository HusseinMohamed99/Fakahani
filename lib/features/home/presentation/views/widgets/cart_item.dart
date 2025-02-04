import 'package:fakahani/core/helpers/constants/constants.dart';
import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/core/widgets/custom_cached_network_image.dart';
import 'package:fakahani/gen/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class CartItem extends StatelessWidget {
  const CartItem({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 73.w,
          height: 92.h,
          decoration: const BoxDecoration(color: ColorManager.lighterBlue),
          child: const CustomCachedNetworkImageWidget(
            imageURL: Constants.imageTestUrl,
            fit: BoxFit.fill,
          ),
        ),
        horizontalSpacing(kSpacingDefault),
        Column(
          children: [
            Row(
              children: [
                Text(
                  'بطيخ',
                  style: TextStyleManager.bold13(context: context).copyWith(
                    color: ColorManager.darkBlack,
                  ),
                ),
                IconButton(
                    onPressed: () {},
                    icon: SvgPicture.asset(Assets.images.trash)),
              ],
            )
          ],
        ),
      ],
    );
  }
}
