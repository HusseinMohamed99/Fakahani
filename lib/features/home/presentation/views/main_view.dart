import 'dart:async';

import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/widgets/app_floating_bottom_nav.dart';
import 'package:fakahani/core/widgets/fakahani_icons.dart';
import 'package:fakahani/features/home/presentation/logic/cart_cubit/cart_cubit.dart';
import 'package:fakahani/features/home/presentation/logic/cart_cubit/cart_state.dart';
import 'package:fakahani/features/home/presentation/views/widgets/main_view_body_bloc_listener.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MainView extends StatefulWidget {
  const MainView({super.key});

  @override
  State<MainView> createState() => _MainViewState();
}

class _MainViewState extends State<MainView> {
  int currentViewIndex = 0;

  void _onItemTapped(int index) {
    setState(() => currentViewIndex = index);
    // Preserve the old bottom bar's side effect: opening the cart
    // tab always refetches the cart.
    if (index == 2) {
      unawaited(context.read<CartCubit>().fetchCart());
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final localization = context.localization;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: SafeArea(
          child: MainViewBodyBlocListener(
            currentViewIndex: currentViewIndex,
            onBrowseFromCart: () => _onItemTapped(0),
          ),
        ),
        bottomNavigationBar: BlocBuilder<CartCubit, CartState>(
          builder: (context, state) {
            final cartCount = context
                .read<CartCubit>()
                .cartEntity
                .cartItems
                .length;
            return AppFloatingBottomNav(
              selectedIndex: currentViewIndex,
              onItemTapped: _onItemTapped,
              items: [
                AppNavItem(
                  icon: Icons.home_rounded,
                  fakahaniIcon: FakahaniIconKind.home,
                  label: localization.home,
                ),
                AppNavItem(
                  icon: Icons.shopping_bag_outlined,
                  fakahaniIcon: FakahaniIconKind.categories,
                  label: localization.products,
                ),
                AppNavItem(
                  icon: Icons.shopping_cart_outlined,
                  fakahaniIcon: FakahaniIconKind.cart,
                  label: localization.cart,
                  badgeCount: cartCount,
                ),
                AppNavItem(
                  icon: Icons.person_outline_rounded,
                  fakahaniIcon: FakahaniIconKind.profile,
                  label: localization.my_account,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
