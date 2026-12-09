import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/navigation_extension.dart';
import 'package:fakahani/core/logic/product_filter/product_filter.dart';
import 'package:fakahani/core/routing/routes.dart';
import 'package:fakahani/core/widgets/app_button.dart';
import 'package:fakahani/features/home/presentation/logic/cart_cubit/cart_cubit.dart';
import 'package:fakahani/features/home/presentation/logic/cart_cubit/cart_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Checkout CTA showing the final total (subtotal + delivery).
/// Disabled while the cart is empty.
class CartCheckoutButton extends StatelessWidget {
  const CartCheckoutButton({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
      builder: (context, state) {
        final cart = context.read<CartCubit>().cartEntity;
        final isEmpty = cart.cartItems.isEmpty;
        final localization = context.localization;
        return AppButton.primary(
          label: isEmpty
              ? localization.checkout
              : '${localization.checkout} · '
                  '${formatPriceValue(cart.totalWithDelivery)} '
                  '${localization.egp}',
          icon: Icons.shopping_cart_checkout_outlined,
          onPressed: isEmpty
              ? null
              : () => context.pushNamed(
                    Routes.checkoutView,
                    arguments: cart,
                  ),
        );
      },
    );
  }
}
