import 'package:fakahani/features/home/presentation/views/cart_view.dart';
import 'package:fakahani/features/home/presentation/views/products_view.dart';
import 'package:fakahani/features/home/presentation/views/profile_view.dart';
import 'package:fakahani/features/home/presentation/views/widgets/home_view.dart';
import 'package:flutter/material.dart';

class MainViewBody extends StatelessWidget {
  const MainViewBody({
    super.key,
    required this.currentViewIndex,
    this.onBrowseFromCart,
  });

  final int currentViewIndex;

  /// Lets the empty-cart "browse" action switch to the home tab
  /// instead of stacking a second main view.
  final VoidCallback? onBrowseFromCart;

  @override
  Widget build(BuildContext context) {
    return IndexedStack(
      index: currentViewIndex,
      children: [
        const HomeView(),
        const ProductsView(),
        CartView(onBrowse: onBrowseFromCart),
        const ProfileView(),
      ],
    );
  }
}
