import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/features/checkout/presentation/views/widgets/order_summary_widget.dart';
import 'package:fakahani/features/checkout/presentation/views/widgets/shipping_address_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PaymentSection extends StatelessWidget {
  const PaymentSection({super.key, required this.pageController});
  final PageController pageController;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: kSpacingDefault.h,
      children: [
        const OrderSummaryWidget(),
        ShippingAddressWidget(pageController: pageController),
      ],
    );
  }
}
