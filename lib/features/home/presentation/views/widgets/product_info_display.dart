import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/core/widgets/custom_button.dart';
import 'package:fakahani/features/home/data/model/product_attributes.dart';
import 'package:fakahani/features/home/presentation/views/widgets/cart_item_action_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class ProductInfoDisplay extends StatelessWidget {
  const ProductInfoDisplay({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: kSpacingSmall.h,
      children: [
        const ProductInfoCardDiscription(),
        Row(
          spacing: kSpacingSmall.w,
          children: [
            Icon(Icons.star, color: ColorManager.yellowishBrown, size: 24.sp),
            Text(
              '4.5',
              style: TextStyleManager.semiBold13(
                context: context,
                color: ColorManager.darkBlack,
              ),
            ),
            Text(
              '(30+)',
              style: TextStyleManager.regular13(
                context: context,
                color: ColorManager.lightGreyishBrown,
              ),
            ),
            Text(
              'المراجعه',
              style: TextStyleManager.bold13(
                context: context,
                color: ColorManager.primaryGreen,
                decoration: TextDecoration.underline,
              ),
            ),
          ],
        ),
        const TextDiscription(),
        verticalSpacing(kSpacingSmall),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: kSpacingDefault.h,
            mainAxisSpacing: kSpacingDefault.w,
            childAspectRatio: 363 / 214,
          ),
          itemCount: productSubAttributes.length,
          itemBuilder: (context, index) {
            return ProductInfoCard(
              title: productAttributes,
              subTitle: productSubAttributes,
              images: productImages,
              index: index,
            );
          },
        ),
        verticalSpacing(kSpacingDefault),
        CustomButton(text: context.localization.add_to_cart, onPressed: () {}),
      ],
    );
  }
}

class ProductInfoCard extends StatelessWidget {
  const ProductInfoCard({
    super.key,
    required this.index,
    required this.title,
    required this.subTitle,
    required this.images,
  });
  final int index;
  final List<String> title;
  final List<String> subTitle;
  final List<String> images;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
      decoration: ShapeDecoration(
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: ColorManager.lighterGrey),
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (index == 3)
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '(256)',
                          style: TextStyleManager.semiBold13(
                            context: context,
                            color: ColorManager.greyishBlue,
                          ),
                        ),
                        TextSpan(
                          text: ' 4.8',
                          style: TextStyleManager.bold16(
                            context: context,
                            color: ColorManager.forestGreen,
                          ),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.right,
                  )
                else
                  Text(
                    title[index],
                    style: TextStyleManager.bold16(
                      context: context,
                      color: ColorManager.forestGreen,
                    ),
                  ),
                verticalSpacing(kSpacingSmaller),
                Text(
                  subTitle[index],
                  style: TextStyleManager.semiBold13(
                    context: context,
                    color: ColorManager.greyishBlue,
                  ),
                ),
              ],
            ),
          ),
          SvgPicture.asset(images[index], width: 35.w, height: 35.h),
        ],
      ),
    );
  }
}

class TextDiscription extends StatelessWidget {
  const TextDiscription({super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      'ينتمي إلى الفصيلة القرعية ولثمرته لُب حلو المذاق وقابل للأكل، وبحسب علم النبات فهي تعتبر ثمار لبيّة، تستعمل لفظة البطيخ للإشارة إلى النبات نفسه أو إلى الثمرة تحديداً',
      style: TextStyleManager.regular13(
        context: context,
        color: ColorManager.greyishBlue,
      ),
    );
  }
}

class ProductInfoCardDiscription extends StatelessWidget {
  const ProductInfoCardDiscription({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: kSpacingSmaller.h,
          children: [
            Text(
              'بطيخ',
              textAlign: TextAlign.right,
              style: TextStyleManager.bold16(
                context: context,
              ).copyWith(color: ColorManager.darkBlack),
            ),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '20 جنيه',
                    style: TextStyleManager.bold13(
                      context: context,
                    ).copyWith(color: ColorManager.vibrantOrange),
                  ),
                  TextSpan(
                    text: ' / ',
                    style: TextStyleManager.semiBold13(
                      context: context,
                    ).copyWith(color: ColorManager.softOrange),
                  ),
                  TextSpan(
                    text: context.localization.kilo,
                    style: TextStyleManager.semiBold13(
                      context: context,
                    ).copyWith(color: ColorManager.softOrange),
                  ),
                ],
              ),
              textAlign: TextAlign.right,
            ),
          ],
        ),
        const Spacer(),
        CustomShoppingActionButton(
          iconHeight: 36.h,
          iconWidth: 36.w,
          iconSize: 28.sp,
          icon: Icons.add,
          onPressed: () {
            // context.read<CartCubit>().addProduct(productEntity);
          },
          color: ColorManager.primaryGreen,
          iconColor: ColorManager.pureWhite,
        ),
        Text(
          '7',
          textAlign: TextAlign.center,
          style: TextStyleManager.bold16(
            context: context,
          ).copyWith(color: ColorManager.darkBlack),
        ).hPadding(kPaddingDefaultHorizontal),
        CustomShoppingActionButton(
          iconHeight: 36.h,
          iconWidth: 36.w,
          iconColor: ColorManager.darkGrey,
          icon: Icons.remove,
          color: ColorManager.lighterBlue,
          onPressed: () {
            // context.read<CartCubit>().addProduct(productEntity);
          },
        ),
      ],
    );
  }
}
