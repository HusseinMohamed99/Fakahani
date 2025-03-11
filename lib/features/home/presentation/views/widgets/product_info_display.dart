import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/logic/products_cubit/products_cubit.dart';
import 'package:fakahani/core/logic/products_cubit/products_state.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/core/widgets/custom_button.dart';
import 'package:fakahani/features/home/data/model/product_attributes.dart';
import 'package:fakahani/features/home/presentation/logic/cart_cubit/cart_cubit.dart';
import 'package:fakahani/features/home/presentation/logic/cart_cubit/cart_state.dart';
import 'package:fakahani/features/home/presentation/views/widgets/cart_item_action_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class ProductInfoDisplay extends StatelessWidget {
  const ProductInfoDisplay({super.key, required this.productEntity});
  final ProductEntity productEntity;

  @override
  Widget build(BuildContext context) {
    return 
         Column(
          spacing: kSpacingSmall.h,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProductInfoCardDiscription(productEntity: productEntity),
            ReviewWidget(productEntity: productEntity),
            TextDiscription(description: productEntity.description),
            verticalSpacing(kSpacingSmall),
            ProductInfoCard(productEntity: productEntity),
            verticalSpacing(kSpacingDefault),
            CustomButton(
              text: context.localization.add_to_cart,
              onPressed: () {
                context.read<CartCubit>().addProduct(productEntity);
              },
            ),
          ],
        );
   

  }
}

class ProductInfoCardDiscription extends StatelessWidget {
  const ProductInfoCardDiscription({super.key, required this.productEntity});

  final ProductEntity productEntity;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: kSpacingSmaller.h,
          children: [
            Text(
              productEntity.name,
              textAlign: TextAlign.right,
              style: TextStyleManager.bold16(
                context: context,
              ).copyWith(color: ColorManager.darkBlack),
            ),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text:
                        '${productEntity.price.toString()} ${context.localization.egp}',
                    style: TextStyleManager.bold13(
                      context: context,
                    ).copyWith(color: ColorManager.vibrantOrange),
                  ),
                  TextSpan(
                    text: ' / ${context.localization.kilo}',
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
                            context.read<CartCubit>().addProduct(productEntity);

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
          onPressed: () {},
        ),
      ],
    );
  }
}

class ReviewWidget extends StatelessWidget {
  const ReviewWidget({super.key, required this.productEntity});

  final ProductEntity productEntity;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: kSpacingSmall.w,
      children: [
        Icon(Icons.star, color: ColorManager.yellowishBrown, size: 24.sp),
        Text(
          productEntity.avgRating.toString(),
          style: TextStyleManager.semiBold13(
            context: context,
            color: ColorManager.darkBlack,
          ),
        ),
        Text(
          '(+${productEntity.ratingCount.toString()})',
          style: TextStyleManager.regular13(
            context: context,
            color: ColorManager.lightGreyishBrown,
          ),
        ),
        GestureDetector(
          onTap: () {},
          child: Text(
            'المراجعه',
            style: TextStyleManager.bold13(
              context: context,
              color: ColorManager.primaryGreen,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ],
    );
  }
}

class TextDiscription extends StatelessWidget {
  const TextDiscription({super.key, required this.description});
  final String description;
  @override
  Widget build(BuildContext context) {
    return Text(
      description,

      style: TextStyleManager.regular13(
        context: context,
        color: ColorManager.greyishBlue,
      ),
    );
  }
}

class ProductInfoCard extends StatelessWidget {
  const ProductInfoCard({super.key, required this.productEntity});
  final ProductEntity productEntity;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildRow(context, [
          _buildExpiryCard(context),
          _buildOrganicCard(context),
        ]),
        SizedBox(height: kSpacingDefault.h),
        _buildRow(context, [
          _buildCaloriesCard(context),
          _buildRatingCard(context),
        ]),
      ],
    );
  }

  Widget _buildRow(BuildContext context, List<Widget> children) {
    return Row(
      children:
          children
              .map(
                (child) => Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: kSpacingDefault.w / 2,
                    ),
                    child: child,
                  ),
                ),
              )
              .toList(),
    );
  }

  Widget _buildInfoContainer({
    required BuildContext context,
    required List<Widget> textWidgets,
    required String iconPath,
  }) {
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
              children: textWidgets,
            ),
          ),
          SvgPicture.asset(iconPath, width: 35.w, height: 35.h),
        ],
      ),
    );
  }

  Widget _buildExpiryCard(BuildContext context) {
    return _buildInfoContainer(
      context: context,
      iconPath: productImages[0],
      textWidgets: [
        Text(
          '${productEntity.expiryMonth} شهر',
          style: TextStyleManager.bold16(
            context: context,
            color: ColorManager.forestGreen,
          ),
        ),
        verticalSpacing(kSpacingSmaller),
        Text(
          'الصلاحية',
          style: TextStyleManager.semiBold13(
            context: context,
            color: ColorManager.greyishBlue,
          ),
        ),
      ],
    );
  }

  Widget _buildOrganicCard(BuildContext context) {
    return _buildInfoContainer(
      context: context,
      iconPath: productImages[1],
      textWidgets: [
        Text(
          '100%',
          style: TextStyleManager.bold16(
            context: context,
            color: ColorManager.forestGreen,
          ),
        ),
        verticalSpacing(kSpacingSmaller),
        Text(
          productEntity.isOrganic ? 'اورجانيك' : 'غير اورجانيك',
          style: TextStyleManager.semiBold13(
            context: context,
            color: ColorManager.greyishBlue,
          ),
        ),
      ],
    );
  }

  Widget _buildCaloriesCard(BuildContext context) {
    return _buildInfoContainer(
      context: context,
      iconPath: productImages[2],
      textWidgets: [
        Text(
          '${productEntity.numberOfCalories} كالورى',
          style: TextStyleManager.bold16(
            context: context,
            color: ColorManager.forestGreen,
          ),
        ),
        verticalSpacing(kSpacingSmaller),
        Text(
          '${productEntity.uintAmount} جرام',
          style: TextStyleManager.semiBold13(
            context: context,
            color: ColorManager.greyishBlue,
          ),
        ),
      ],
    );
  }

  Widget _buildRatingCard(BuildContext context) {
    return _buildInfoContainer(
      context: context,
      iconPath: productImages[3],
      textWidgets: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: '(${productEntity.ratingCount}) ',
                style: TextStyleManager.semiBold13(
                  context: context,
                  color: ColorManager.greyishBlue,
                ),
              ),
              TextSpan(
                text: '${productEntity.avgRating}',
                style: TextStyleManager.bold16(
                  context: context,
                  color: ColorManager.forestGreen,
                ),
              ),
            ],
          ),
          textAlign: TextAlign.right,
        ),
        verticalSpacing(kSpacingSmaller),
        Text(
          'Reviews',
          style: TextStyleManager.semiBold13(
            context: context,
            color: ColorManager.greyishBlue,
          ),
        ),
      ],
    );
  }
}
