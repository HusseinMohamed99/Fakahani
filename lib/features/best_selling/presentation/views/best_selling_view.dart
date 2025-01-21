import 'package:fakahani/features/best_selling/presentation/views/widgets/best_selling_view_body.dart';
import 'package:flutter/material.dart';

class BestSellingView extends StatelessWidget {
  const BestSellingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      // appBar: customAppBar(
      //   context,
      //   title: context.localization.best_selling,
      //   isAction: true,
      // ),
      body: SafeArea(
        child: BestSellingViewBody(),
      ),
    );
  }
}
