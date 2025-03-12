import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/responsive_size_extension.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/widgets/custom_primary_app_bar.dart';
import 'package:flutter/material.dart';

class CheckOutViewBody extends StatelessWidget {
  const CheckOutViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CustomPrimaryAppBar(
          title: context.localization.shipping,
          isTrailing: false,
        ).allPadding(
          vPadding: kPaddingDefaultVertical,
          hPadding: kPaddingDefaultHorizontal,
        ),
        const SizedBox(height: 200, child: CustomStepperWidget()),
        // Expanded(
        //   child: CustomScrollView(
        //     slivers: [

        //     ],
        //   ),
        // ),
      ],
    );
  }
}

class CustomStepperWidget extends StatelessWidget {
  const CustomStepperWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Stepper(
      type: StepperType.horizontal,
      steps: const [
        Step(
          title: Text('Step 1'),
          content: Column(children: <Widget>[ShippingWidgets()]),
        ),
        Step(
          title: Text('Step 2'),
          content: Column(children: <Widget>[AddressWidgets()]),
        ),
        Step(
          title: Text('Step 3'),
          content: Column(children: <Widget>[PaymentWidgets()]),
        ),
        Step(
          title: Text('Step 4'),
          content: Column(children: <Widget>[ReviewPaymentWidgets()]),
        ),
      ],
    );
  }
}

class ShippingWidgets extends StatelessWidget {
  const ShippingWidgets({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.red,
      height: 100,
      width: context.width,
      alignment: Alignment.center,
      child: const Text(
        'Shipping Widgets',
        style: TextStyle(fontSize: 20, color: Colors.white),
      ),
    );
  }
}

class AddressWidgets extends StatelessWidget {
  const AddressWidgets({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.yellow,
      height: 100,
      width: context.width,
      alignment: Alignment.center,
      child: const Text(
        'Address Widgets',
        style: TextStyle(fontSize: 20, color: Colors.white),
      ),
    );
  }
}

class PaymentWidgets extends StatelessWidget {
  const PaymentWidgets({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.green,
      height: 100,
      width: context.width,
      alignment: Alignment.center,
      child: const Text(
        'Payment Widgets',
        style: TextStyle(fontSize: 20, color: Colors.white),
      ),
    );
  }
}

class ReviewPaymentWidgets extends StatelessWidget {
  const ReviewPaymentWidgets({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.red,
      height: 100,
      width: context.width,
      alignment: Alignment.center,
      child: const Text(
        'Review Payment Widgets',
        style: TextStyle(fontSize: 20, color: Colors.white),
      ),
    );
  }
}
