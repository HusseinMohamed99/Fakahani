import 'package:fakahani/core/helpers/extensions/responsive_size_extension.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/functions/get_user.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/core/widgets/custom_cached_network_image.dart';
import 'package:fakahani/gen/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class AvatarImageWidget extends StatelessWidget {
  const AvatarImageWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: context.width,
      height: 89.h,
      child: Row(
        spacing: kSpacingXLarge.w,
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.bottomCenter,
            children: [
              Container(
                width: 73.w,
                height: 73.h,
                decoration: const ShapeDecoration(
                  color: ColorManager.primaryGreen,
                  shape: OvalBorder(),
                ),
                child: CustomCachedNetworkImageWidget(
                  imageURL: getUser().image,
                  fit: BoxFit.cover,
                ),
              ),
              Positioned(
                right: 0,
                left: 0,
                top: 57.h,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  width: 40.w,
                  height: 40.h,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF9F9F9),
                    shape: BoxShape.circle,
                    border: Border.fromBorderSide(
                      BorderSide(color: ColorManager.pureWhite),
                    ),
                  ),
                  child: SvgPicture.asset(Assets.images.camera),
                ),
              ),
            ],
          ),
          Expanded(
            child: Column(
              spacing: kSpacingSmaller.h,
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  getUser().name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyleManager.bold13(
                    context: context,
                  ).copyWith(color: ColorManager.darkBlack),
                ),
                Text(
                  getUser().email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyleManager.regular13(context: context),
                ),
              ],
            ),
          ),
        ],
      ),
    ).onlyPadding(bottomPadding: kPaddingDefaultVertical.h);
  }
}
