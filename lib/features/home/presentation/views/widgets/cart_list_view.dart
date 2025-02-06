import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/features/home/domain/entities/cart_item_entity.dart';
import 'package:fakahani/features/home/presentation/views/widgets/cart_item.dart';
import 'package:flutter/material.dart';

class CartListView extends StatelessWidget {
  const CartListView({super.key, required this.cartItems});
  final List<CartItemEntity> cartItems;
  @override
  Widget build(BuildContext context) {
    return SliverList.separated(
      separatorBuilder: (context, index) {
        return verticalSpacing(kSpacingSmaller);
      },
      itemBuilder: (context, index) {
        return CartItem(
          cartItemEntity: cartItems[index],
        );
      },
      itemCount: cartItems.length,
    );
  }
}
