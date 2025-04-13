import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/features/home/presentation/logic/cart_cubit/cart_cubit.dart';
import 'package:fakahani/features/home/presentation/views/widgets/cart_item_action_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ProductInfoCardDiscription extends StatelessWidget {
  const ProductInfoCardDiscription({super.key, required this.productEntity});

  final ProductEntity productEntity;

  @override
  Widget build(BuildContext context) {
    //  final cartCubit = context.watch<CartCubit>();
    // // final cartItem = cartCubit.cartEntity.getCartItemOrNull(productEntity);
    // final quantity = cartItem?.quantity ?? 0;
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
          "8",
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
        // if (cartItem != null) {
        //       if (cartItem.quantity > 1) {
        //         context.read<CartCubit>().decreaseQuantity(cartItem);
        //       } else {
        //         context.read<CartCubit>().removeCartItem(cartItem);
        //       }
        //     }
          },
        ),
      ],
    );
  }
}
