import 'package:fakahani/features/home/presentation/views/widgets/cart_view_body.dart';
import 'package:flutter/material.dart';

class CartView extends StatelessWidget {
  const CartView({super.key, this.onBrowse});

  /// Switches back to the home tab from the empty-cart state.
  final VoidCallback? onBrowse;

  @override
  Widget build(BuildContext context) {
    return CartViewBody(onBrowse: onBrowse);
  }
}
