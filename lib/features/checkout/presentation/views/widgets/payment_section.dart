import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/features/checkout/presentation/views/widgets/order_summry_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PaymentSection extends StatelessWidget {
  const PaymentSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: kSpacingSmall.h,
      children: const [OrderSummryWidget()],
    );
  }
}
