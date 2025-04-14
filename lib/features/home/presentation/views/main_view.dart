import 'package:fakahani/features/home/presentation/views/widgets/custom_bottom_navigation_bar.dart';
import 'package:fakahani/features/home/presentation/views/widgets/main_view_body_bloc_listener.dart';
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
          child: MainViewBodyBlocListener(currentViewIndex: currentViewIndex),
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
