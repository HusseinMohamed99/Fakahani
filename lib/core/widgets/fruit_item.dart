import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/core/widgets/custom_cached_network_image.dart';
import 'package:fakahani/gen/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class FruitItem extends StatelessWidget {
  const FruitItem({super.key, required this.productEntity});
  final ProductEntity productEntity;
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: ShapeDecoration(
        color: ColorManager.cardBackgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(kBorderRadiusRounded).r,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 0,
            right: 0,
            child: IconButton(
              onPressed: () {},
              icon: SvgPicture.asset(
                const $AssetsImagesGen().heartIcon,
                width: kSizeMediumWidth.w,
                height: kSizeMediumHeight.h,
              ),
            ),
          ),
          Positioned.fill(
            child: Column(
              children: [
                verticalSpacing(kSpacingDefault),
                const Flexible(
                  child: CustomCachedNetworkImageWidget(
                    imageURL: 'https://via.placeholder.com/200x150',
                  ),
                ),
                verticalSpacing(kSpacingXLarge),
                ListTile(
                  title: Text(
                    productEntity.name,
                    textAlign: TextAlign.right,
                    style: TextStyleManager.semiBold13(context: context)
                        .copyWith(color: ColorManager.darkBlack),
                  ),
                  subtitle: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '${productEntity.price} جنيه',
                          style: TextStyleManager.bold13(context: context)
                              .copyWith(
                            color: ColorManager.vibrantOrange,
                          ),
                        ),
                        TextSpan(
                          text: ' / ',
                          style: TextStyleManager.semiBold13(context: context)
                              .copyWith(
                            color: ColorManager.softOrange,
                          ),
                        ),
                        TextSpan(
                          text: 'الكيلو',
                          style: TextStyleManager.semiBold13(context: context)
                              .copyWith(
                            color: ColorManager.softOrange,
                          ),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.right,
                  ),
                  trailing: IconButton(
                    style: IconButton.styleFrom(
                      backgroundColor: ColorManager.primaryGreen,
                      shape: const CircleBorder(),
                    ),
                    onPressed: () {},
                    icon: Icon(
                      Icons.add,
                      color: ColorManager.pureWhite,
                      size: kIconSizeDefault.sp,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
