import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/snack_bar_extension.dart';
import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/widgets/custom_button.dart';
import 'package:fakahani/features/checkout/domain/entities/order_entity.dart';
import 'package:fakahani/features/checkout/presentation/logic/order_cubit/add_order_cubit.dart';
import 'package:fakahani/features/checkout/presentation/views/widgets/check_out_steps.dart';
import 'package:fakahani/features/checkout/presentation/views/widgets/check_out_steps_page_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_paypal_payment/flutter_paypal_payment.dart';

class CheckOutViewBody extends StatefulWidget {
  const CheckOutViewBody({super.key});

  @override
  State<CheckOutViewBody> createState() => _CheckOutViewBodyState();
}

class _CheckOutViewBodyState extends State<CheckOutViewBody> {
  late PageController pageController;
  ValueNotifier<AutovalidateMode> valueNotifier = ValueNotifier(
    AutovalidateMode.disabled,
  );

  @override
  void initState() {
    pageController = PageController();
    pageController.addListener(() {
      setState(() {
        currentStepPage = pageController.page!.toInt();
      });
    });
    super.initState();
  }

  @override
  void dispose() {
    pageController.dispose();
    valueNotifier.dispose();
    super.dispose();
  }

  int currentStepPage = 0;
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CheckOutSteps(
          currentStepPage: currentStepPage,
          pageController: pageController,
        ),
        verticalSpacing(kSpacingLarge),
        Expanded(
          child: CheckoutStepsPageView(
            pageController: pageController,
            formKey: formKey,
            valueListenable: valueNotifier,
          ),
        ),
        CustomButton(
          text: getNextButtonText(currentStepPage),
          onPressed: () {
            if (currentStepPage == 0) {
              _handleShippingSectionValidation(context);
            } else if (currentStepPage == 1) {
              _handleAddressSectionValidation(context);
            } else {
              _processPayment(context);
            }
          },
        ),
        verticalSpacing(kSpacingLarge),
      ],
    );
  }

  void _handleShippingSectionValidation(BuildContext context) {
    if (context.read<OrderEntity>().payWithCash != null) {
      pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeIn,
      );
    } else {
      context.showSnackBar('يرجي تحديد طريقه الدفع');
    }
  }

  String getNextButtonText(int currentIndex) {
    switch (currentIndex) {
      case 0:
        return context.localization.next;
      case 1:
        return context.localization.next;
      case 2:
        return 'الدفع عبر PayPal';
      default:
        return context.localization.next;
    }
  }

  void _handleAddressSectionValidation(BuildContext context) {
    if (formKey.currentState!.validate()) {
      formKey.currentState!.save();
      pageController.animateToPage(
        currentStepPage + 1,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeIn,
      );
    } else {
      valueNotifier.value = AutovalidateMode.onUserInteraction;
    }
  }

  void _processPayment(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (BuildContext context) => PaypalCheckoutView(
              sandboxMode: true,
              clientId: '',
              secretKey: '',
              transactions: const [
                {
                  'amount': {
                    'total': '70',
                    'currency': 'USD',
                    'details': {
                      'subtotal': '70',
                      'shipping': '0',
                      'shipping_discount': 0,
                    },
                  },
                  'description': 'The payment transaction description.',
                  // "payment_options": {
                  //   "allowed_payment_method":
                  //       "INSTANT_FUNDING_SOURCE"
                  // },
                  'item_list': {
                    'items': [
                      {
                        'name': 'Apple',
                        'quantity': 4,
                        'price': '5',
                        'currency': 'USD',
                      },
                      {
                        'name': 'Pineapple',
                        'quantity': 5,
                        'price': '10',
                        'currency': 'USD',
                      },
                    ],

                    // shipping address is not required though
                    //   "shipping_address": {
                    //     "recipient_name": "tharwat",
                    //     "line1": "Alexandria",
                    //     "line2": "",
                    //     "city": "Alexandria",
                    //     "country_code": "EG",
                    //     "postal_code": "21505",
                    //     "phone": "+00000000",
                    //     "state": "Alexandria"
                    //  },
                  },
                },
              ],
              note: 'Contact us for any questions on your order.',
              onSuccess: (Map params) async {
                print('onSuccess: $params');
              },
              onError: (error) {
                print('onError: $error');
                Navigator.pop(context);
              },
              onCancel: () {
                print('cancelled:');
              },
            ),
      ),
    );
  }
}
