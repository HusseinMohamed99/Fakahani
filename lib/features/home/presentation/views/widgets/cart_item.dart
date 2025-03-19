import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/core/widgets/custom_cached_network_image.dart';
import 'package:fakahani/features/home/domain/entities/cart_item_entity.dart';
import 'package:fakahani/features/home/presentation/logic/cart_cubit/cart_cubit.dart';
import 'package:fakahani/features/home/presentation/logic/cart_item_cubit/cart_item_cubit.dart';
import 'package:fakahani/features/home/presentation/logic/cart_item_cubit/cart_item_state.dart';
import 'package:fakahani/features/home/presentation/views/widgets/cart_item_action_button.dart';
import 'package:fakahani/features/home/presentation/views/widgets/custom_item_action_button.dart';
import 'package:fakahani/gen/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class CartItem extends StatelessWidget {
  const CartItem({super.key, required this.cartItemEntity});
  final CartItemEntity cartItemEntity;
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartItemCubit, CartItemState>(
      buildWhen: (previous, current) {
        if (current is CartItemUpdated) {
          if (current.cartItemEntity == cartItemEntity) {
            return true;
          }
        }
        return false;
      },
      builder: (context, state) {
        return Container(
          padding: EdgeInsets.symmetric(
            horizontal: kPaddingDefaultHorizontal.w,
            vertical: kPaddingSmallVertical.h,
          ),
          decoration: const ShapeDecoration(
            shape: RoundedRectangleBorder(
              side: BorderSide(
                strokeAlign: BorderSide.strokeAlignCenter,
                color: ColorManager.softGray,
              ),
            ),
          ),
          child: IntrinsicHeight(
            child: Row(
              children: [
                Container(
                  width: 73.w,
                  height: 92.h,
                  decoration: const BoxDecoration(
                    color: ColorManager.lighterBlue,
                  ),
                  child: CustomCachedNetworkImageWidget(
                    imageURL: cartItemEntity.productEntity.imageURL!,
                    fit: BoxFit.fitWidth,
                  ),
                ),
                horizontalSpacing(kSpacingDefault),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            cartItemEntity.productEntity.name,
                            style: TextStyleManager.bold13(
                              context: context,
                            ).copyWith(color: ColorManager.darkBlack),
                          ),
                          const Spacer(),
                          GestureDetector(
                            onTap: () {
                              context.read<CartCubit>().removeCartItem(
                                cartItemEntity,
                              );
                            },
                            child: SvgPicture.asset(Assets.images.trash),
                          ),
                        ],
                      ),
                      Text(
                        '${cartItemEntity.calculateTotalWeight()} ${context.localization.kilo}',
                        textAlign: TextAlign.right,
                        style: TextStyleManager.regular13(
                          context: context,
                        ).copyWith(color: ColorManager.vibrantOrange),
                      ),
                      Row(
                        children: [
                         Row(
                            children: [
                              CustomShoppingActionButton(
                                iconColor: ColorManager.pureWhite,
                                icon: Icons.add,
                                color: ColorManager.primaryGreen,
                                onPressed: () {
                                  cartItemEntity.increaseQuantity();
                                  context.read<CartItemCubit>().updateCartItem(
                                    cartItemEntity,
                                  );
                                },
                              ),
                              Text(
                                cartItemEntity.count.toString(),
                                textAlign: TextAlign.center,
                                style: TextStyleManager.bold16(
                                  context: context,
                                ).copyWith(color: ColorManager.darkBlack),
                              ).hPadding(kPaddingDefaultHorizontal),
                              CustomShoppingActionButton(
                                iconColor: ColorManager.darkGrey,
                                icon: Icons.remove,
                                color: ColorManager.lighterBlue,
                                onPressed: () {
                                  cartItemEntity.decrementQuantity();
                                  context.read<CartItemCubit>().updateCartItem(
                                    cartItemEntity,
                                  );
                                },
                              ),
                            ],
                          ),
                          const Spacer(),
                          Text(
                            '${cartItemEntity.calculateTotalPrice()} ${context.localization.egp}',
                            style: TextStyleManager.bold16(
                              context: context,
                            ).copyWith(color: ColorManager.vibrantOrange),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
