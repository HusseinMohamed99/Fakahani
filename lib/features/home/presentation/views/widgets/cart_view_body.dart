import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/navigation_extension.dart';
import 'package:fakahani/core/helpers/extensions/responsive_size_extension.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/routing/routes.dart';
import 'package:fakahani/core/widgets/custom_primary_app_bar.dart';
import 'package:fakahani/features/home/presentation/logic/cart_cubit/cart_cubit.dart';
import 'package:fakahani/features/home/presentation/views/widgets/cart_checkout_button.dart';
import 'package:fakahani/features/home/presentation/views/widgets/cart_header.dart';
import 'package:fakahani/features/home/presentation/views/widgets/cart_list_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CartViewBody extends StatelessWidget {
  const CartViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isCartEmpty =
        context.watch<CartCubit>().cartEntity.cartItems.isEmpty;
    return Column(
      children: [
        CustomPrimaryAppBar(
          title: context.localization.cart_title,
          isTrailing: false,
          isLeading: false,
        ).allPadding(
          hPadding: kPaddingDefaultHorizontal,
          vPadding: kPaddingDefaultHorizontal,
        ),
        verticalSpacing(kSpacingDefault),
        Expanded(
          child: Stack(
            children: [
              CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: CartHeader(
                      itemCount:
                          context
                              .watch<CartCubit>()
                              .cartEntity
                              .cartItems
                              .length,
                    ),
                  ),
                  SliverToBoxAdapter(child: verticalSpacing(kSpacingXLarge)),
                  CartListView(
                    cartItems: context.watch<CartCubit>().cartEntity.cartItems,
                  ),
                ],
              ).vPadding(kPaddingDefaultVertical),
              Positioned(
                left: 0,
                right: 0,
                bottom: context.height * 0.05,
                child: CartCheckoutButton(
                  isCartEmpty: isCartEmpty,
                  onPressed: () {
                    context.pushNamed(Routes.checkoutView);
                  },
                ).hPadding(kPaddingDefaultHorizontal),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
