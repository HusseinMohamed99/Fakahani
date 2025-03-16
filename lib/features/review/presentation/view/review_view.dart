import 'package:fakahani/features/review/presentation/view/widgets/review_body_view.dart';
import 'package:flutter/material.dart';

class ReviewView extends StatelessWidget {
  const ReviewView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(child: ReviewBodyView()),
    );
  }
}