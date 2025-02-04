import 'package:fakahani/features/home/presentation/views/widgets/cart_item.dart';
import 'package:flutter/material.dart';

class CartListView extends StatelessWidget {
  const CartListView({super.key});

  @override
  Widget build(BuildContext context) {
    return SliverList.builder(
      itemBuilder: (context, index) {
        return const CartItem();
      },
      itemCount: 10,
    );
  }
}
