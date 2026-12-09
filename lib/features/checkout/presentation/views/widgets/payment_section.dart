import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/features/checkout/presentation/views/widgets/checkout_extras_section.dart';
import 'package:fakahani/features/checkout/presentation/views/widgets/order_summary_widget.dart';
import 'package:fakahani/features/checkout/presentation/views/widgets/shipping_address_widget.dart';
import 'package:flutter/material.dart';

/// Step 3: coupon/loyalty/gift extras, order summary and
/// delivery address. Placing the order (cash on delivery) is
/// the button below the steps. Extras mutate the shared
/// OrderEntity; [setState] here refreshes the summary.
class PaymentSection extends StatefulWidget {
  const PaymentSection({super.key, required this.pageController});

  final PageController pageController;

  @override
  State<PaymentSection> createState() => _PaymentSectionState();
}

class _PaymentSectionState extends State<PaymentSection> {
  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        CheckoutExtrasSection(
          onChanged: () {
            if (mounted) setState(() {});
          },
        ),
        Gaps.h16,
        const OrderSummaryWidget(),
        Gaps.h12,
        ShippingAddressWidget(pageController: widget.pageController),
      ],
    );
  }
}
