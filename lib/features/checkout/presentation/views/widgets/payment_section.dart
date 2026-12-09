import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/features/checkout/presentation/views/widgets/order_summary_widget.dart';
import 'package:fakahani/features/checkout/presentation/views/widgets/shipping_address_widget.dart';
import 'package:flutter/material.dart';

/// Step 3: order summary + delivery address. Placing the order
/// (cash on delivery) is the button below the steps.
class PaymentSection extends StatelessWidget {
  const PaymentSection({super.key, required this.pageController});

  final PageController pageController;

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        const OrderSummaryWidget(),
        Gaps.h12,
        ShippingAddressWidget(pageController: pageController),
      ],
    );
  }
}
