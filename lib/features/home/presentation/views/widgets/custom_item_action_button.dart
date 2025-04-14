import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/features/home/domain/entities/cart_item_entity.dart';
import 'package:fakahani/features/home/presentation/logic/cart_cubit/cart_cubit.dart';
import 'package:fakahani/features/home/presentation/views/widgets/cart_item_action_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CartItemActionButtons extends StatelessWidget {
  const CartItemActionButtons({
    super.key,
    required this.cartItemEntity,
    required this.productEntity,
    required this.cartCubit,
  });

  final CartItemEntity cartItemEntity;
  final ProductEntity productEntity;
  final CartCubit cartCubit;

  @override
  Widget build(BuildContext context) {
    final cartCubit = context.read<CartCubit>();
    final currentItem = cartCubit.cartEntity.getCartItem(productEntity);
    final quantity = cartCubit.getQuantityOf(productEntity);

    return Row(
      children: [
        CustomShoppingActionButton(
          iconColor: ColorManager.pureWhite,
          icon: Icons.add,
          color: ColorManager.primaryGreen,
          onPressed: () {
            if (currentItem != null) {
              cartCubit.increaseQuantity(currentItem);
            } else {
              cartCubit.addProduct(productEntity);
            }
          },
        ),
        Text(
          quantity.toString(),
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
            if (currentItem != null) {
              cartCubit.decreaseQuantity(currentItem);
            }
          },
        ),
      ],
    );
  }
}
