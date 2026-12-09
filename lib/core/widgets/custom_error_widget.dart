import 'package:fakahani/core/widgets/app_state_view.dart';
import 'package:flutter/material.dart';

/// Legacy error widget kept for existing screens; delegates to
/// [AppStateView.error] so empty/error states look consistent.
class CustomErrorWidget extends StatelessWidget {
  const CustomErrorWidget({super.key, required this.errorMessage});

  final String errorMessage;

  @override
  Widget build(BuildContext context) {
    return AppStateView.error(title: errorMessage);
  }
}
