import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/responsive_size_extension.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/widgets/custom_button.dart';
import 'package:fakahani/core/widgets/custom_primary_app_bar.dart';
import 'package:fakahani/features/home/presentation/logic/cart_cubit/cart_cubit.dart';
import 'package:fakahani/features/home/presentation/logic/cart_item_cubit/cart_item_cubit.dart';
import 'package:fakahani/features/home/presentation/logic/cart_item_cubit/cart_item_state.dart';
import 'package:fakahani/features/home/presentation/views/widgets/cart_header.dart';
import 'package:fakahani/features/home/presentation/views/widgets/cart_list_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CartViewBody extends StatelessWidget {
  const CartViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    bool isCartEmpty = context.watch<CartCubit>().cartEntity.cartItems.isEmpty;
    return Stack(
      children: [
        CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: CustomPrimaryAppBar(
                title: context.localization.cart_title,
                isTrailing: false,
              ).onlyPadding(
                leftPadding: kPaddingDefaultHorizontal,
                rightPadding: kPaddingDefaultHorizontal,
              ),
            ),
            SliverToBoxAdapter(
              child: verticalSpacing(kSpacingDefault),
            ),
            SliverToBoxAdapter(
              child: CartHeader(
                itemCount:
                    context.watch<CartCubit>().cartEntity.cartItems.length,
              ),
            ),
            SliverToBoxAdapter(
              child: verticalSpacing(kSpacingXLarge),
            ),
            CartListView(
              cartItems: context.watch<CartCubit>().cartEntity.cartItems,
            ),
          ],
        ).vPadding(kPaddingDefaultVertical),
        Positioned(
          left: 0,
          right: 0,
          bottom: context.height * 0.05,
          child: CartCheckoutButton(isCartEmpty: isCartEmpty)
              .hPadding(kPaddingDefaultHorizontal),
        ),
      ],
    );
  }
}

class CartCheckoutButton extends StatelessWidget {
  const CartCheckoutButton({
    super.key,
    required this.isCartEmpty,
  });

  final bool isCartEmpty;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartItemCubit, CartItemState>(
      builder: (context, state) {
        return CustomButton(
          text:
              '${context.localization.payment} ${context.watch<CartCubit>().cartEntity.calculateTotalPrice()} ${context.localization.egp}',
          onPressed: () {},
          backgroundColor:
              isCartEmpty ? ColorManager.mediumGrey : ColorManager.primaryGreen,
        );
      },
    );
  }
}
