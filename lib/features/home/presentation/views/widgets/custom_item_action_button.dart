import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/features/home/domain/entities/cart_item_entity.dart';
import 'package:fakahani/features/home/presentation/logic/cart_item_cubit/cart_item_cubit.dart';
import 'package:fakahani/features/home/presentation/views/widgets/cart_item_action_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CartItemActionButtons extends StatelessWidget {
  const CartItemActionButtons({super.key, required this.cartItemEntity});
  final CartItemEntity cartItemEntity;
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CustomShoppingActionButton(
          iconColor: ColorManager.pureWhite,
          icon: Icons.add,
          color: ColorManager.primaryGreen,
          onPressed: () {
            cartItemEntity.increaseQuantity();
            context.read<CartItemCubit>().updateCartItem(cartItemEntity);
          },
        ),
        Text(
          cartItemEntity.quantity.toString(),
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
            context.read<CartItemCubit>().updateCartItem(cartItemEntity);
          },
        ),
      ],
    );
  }
}
