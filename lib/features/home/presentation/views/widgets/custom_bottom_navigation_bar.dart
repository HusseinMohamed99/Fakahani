import 'package:fakahani/features/home/domain/entities/bottom_navigation_bar_entity.dart';
import 'package:fakahani/features/home/presentation/logic/cart_cubit/cart_cubit.dart';
import 'package:fakahani/features/home/presentation/views/widgets/navigation_bar_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CustomBottomNavigationBar extends StatefulWidget {
  const CustomBottomNavigationBar({super.key, required this.onItemTapped});
  final ValueChanged<int> onItemTapped;

  @override
  State<CustomBottomNavigationBar> createState() =>
      _CustomBottomNavigationBarState();
}

class _CustomBottomNavigationBarState extends State<CustomBottomNavigationBar> {
  int selectedIndex = 0;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 375,
      height: 70,
      decoration: const ShapeDecoration(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
        ),
        shadows: [
          BoxShadow(
            color: Color(0x19000000),
            blurRadius: 25,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children:
            bottomNavBarItems(context).asMap().entries.map((entry) {
              final index = entry.key;
              final entity = entry.value;
              return Expanded(
                flex: index == selectedIndex ? 3 : 2,
                child: Semantics(
                  button: true,
                  selected: index == selectedIndex,
                  label: entity.title,
                  child: GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedIndex = index;
                      widget.onItemTapped(index);
                    });
                    if (index == 2) {
                      context.read<CartCubit>().fetchCart();
                    }
                  },
                  child: NavigationBarItem(
                    isSelectedItem: selectedIndex == index,
                    bottomNavigationBarEntity: entity,
                  ),
                  ),
                ),
              );
            }).toList(),
      ),
    );
  }
}
