import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/navigation_extension.dart';
import 'package:fakahani/core/helpers/extensions/snack_bar_extension.dart';
import 'package:fakahani/core/routing/routes.dart';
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
  });


  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartItemCubit, CartItemState>(
      builder: (context, state) {
        final bool isCartEmpty =
        context.watch<CartCubit>().cartEntity.cartItems.isEmpty;
        return CustomButton(
          text:
              '${context.localization.payment} ${context.watch<CartCubit>().cartEntity.calculateTotalPrice()} ${context.localization.egp}',
          onPressed: (){
             if (context
                        .read<CartCubit>()
                        .cartEntity
                        .cartItems
                        .isNotEmpty) {
                      context.pushNamed(Routes.checkoutView,arguments: context
                        .read<CartCubit>()
                        .cartEntity
                        .cartItems);
                    } else {
                      context.showSnackBar(context.localization.empty_cart);
                    }
          },
          backgroundColor:
              isCartEmpty ? ColorManager.mediumGrey : ColorManager.primaryGreen,
        );
      },
    );
  }
}
