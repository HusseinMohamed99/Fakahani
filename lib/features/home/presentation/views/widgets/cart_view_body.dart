import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/widgets/custom_primary_app_bar.dart';
import 'package:fakahani/features/home/presentation/views/widgets/cart_header.dart';
import 'package:fakahani/features/home/presentation/views/widgets/cart_item.dart';
import 'package:flutter/material.dart';

class CartViewBody extends StatelessWidget {
  const CartViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: CustomPrimaryAppBar(
            title: context.localization.cart_title,
            isTrailing: false,
          ).onlyPadding(
            leftPadding: kPaddingDefaultHorizontal,
            rightPadding: kPaddingDefaultHorizontal,
            topPadding: kPaddingDefaultVertical,
          ),
        ),
        SliverToBoxAdapter(
          child: verticalSpacing(kSpacingDefault),
        ),
        const SliverToBoxAdapter(
          child: CartHeader(),
        ),
        SliverToBoxAdapter(
          child: verticalSpacing(kSpacingXLarge),
        ),
        SliverToBoxAdapter(
          child: const CartItem().hPadding(kPaddingDefaultHorizontal),
        ),
      ],
    );
  }
}
