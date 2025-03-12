import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/widgets/custom_button.dart';
import 'package:fakahani/features/home/presentation/logic/cart_cubit/cart_cubit.dart';
import 'package:fakahani/features/home/presentation/logic/cart_item_cubit/cart_item_cubit.dart';
import 'package:fakahani/features/home/presentation/logic/cart_item_cubit/cart_item_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CartCheckoutButton extends StatelessWidget {
  const CartCheckoutButton({
    super.key,
    required this.isCartEmpty, required this.onPressed,
  });

  final bool isCartEmpty;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartItemCubit, CartItemState>(
      builder: (context, state) {
        return CustomButton(
          text:
              '${context.localization.payment} ${context.watch<CartCubit>().cartEntity.calculateTotalPrice()} ${context.localization.egp}',
          onPressed: onPressed,
          backgroundColor:
              isCartEmpty ? ColorManager.mediumGrey : ColorManager.primaryGreen,
        );
      },
    );
  }
}
