import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';

class CustomProgressHud extends StatelessWidget {
  const CustomProgressHud(
      {super.key, required this.isLoading, required this.child});

  final bool isLoading;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    return ModalProgressHUD(
      progressIndicator: SpinKitWaveSpinner(
        color: ColorManager.mediumGreen,
        waveColor: ColorManager.brightGreen,
        trackColor: Color(0xff9ED8A9),
        duration: const Duration(milliseconds: 3000),
        size: 50.0,
      ),
      inAsyncCall: isLoading,
      child: child,
    );
  }
}
