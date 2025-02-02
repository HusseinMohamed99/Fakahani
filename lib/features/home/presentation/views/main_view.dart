import 'package:fakahani/features/home/presentation/views/widgets/custom_bottom_navigation_bar.dart';
import 'package:fakahani/features/home/presentation/views/widgets/home_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class MainView extends StatelessWidget {
  const MainView({super.key});

  @override
  Widget build(BuildContext context) {
    return const AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: SafeArea(child: HomeView()),
        bottomNavigationBar: CustomBottomNavigationBar(),
      ),
    );
  }
}
