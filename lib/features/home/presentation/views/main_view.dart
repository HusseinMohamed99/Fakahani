import 'package:fakahani/features/home/presentation/views/cart_view.dart';
import 'package:fakahani/features/home/presentation/views/products_view.dart';
import 'package:fakahani/features/home/presentation/views/widgets/custom_bottom_navigation_bar.dart';
import 'package:fakahani/features/home/presentation/views/widgets/home_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class MainView extends StatefulWidget {
  const MainView({super.key});

  @override
  State<MainView> createState() => _MainViewState();
}

class _MainViewState extends State<MainView> {
  int currentViewIndex = 0;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: SafeArea(
          child: IndexedStack(
            index: currentViewIndex,
            children: [
              const HomeView(),
              const ProductsView(),
              const CartView(),
            ],
          ),
        ),
        bottomNavigationBar: CustomBottomNavigationBar(
          onItemTapped: (index) {
            currentViewIndex = index;
            setState(() {});
          },
        ),
      ),
    );
  }
}
