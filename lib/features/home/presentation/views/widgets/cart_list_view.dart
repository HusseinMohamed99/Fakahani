import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/features/home/domain/entities/cart_item_entity.dart';
import 'package:fakahani/features/home/presentation/views/widgets/cart_item.dart';
import 'package:flutter/material.dart';

class CartListView extends StatelessWidget {
  const CartListView({super.key, required this.cartItems});

  final List<CartItemEntity> cartItems;

  @override
  Widget build(BuildContext context) {
    return SliverList.separated(
      separatorBuilder: (_, __) => Gaps.h12,
      itemBuilder: (context, index) => CartItem(
        key: ValueKey(cartItems[index].productEntity.code),
        cartItemEntity: cartItems[index],
      ),
      itemCount: cartItems.length,
    );
  }
}
