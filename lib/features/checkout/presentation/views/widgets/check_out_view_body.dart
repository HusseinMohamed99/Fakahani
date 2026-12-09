import 'package:fakahani/core/config/app_config.dart';
import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/navigation_extension.dart';
import 'package:fakahani/core/helpers/extensions/snack_bar_extension.dart';
import 'package:fakahani/core/helpers/functions/app_logs.dart';
import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/widgets/custom_button.dart';
import 'package:fakahani/features/checkout/domain/entities/order_entity.dart';
import 'package:fakahani/features/checkout/domain/entities/paypal_payment_entity/paypal_payment_entity.dart';
import 'package:fakahani/features/checkout/presentation/logic/order_cubit/order_cubit.dart';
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
          onStepChanged: (index) {
            if (index == 0) {
              pageController.animateToPage(
                index,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeIn,
              );
            } else if (index == 1) {
              final orderEntity = context.read<OrderEntity>();
              if (orderEntity.payWithCash != null) {
                pageController.animateToPage(
                  index,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeIn,
                );
              } else {
                context.showSnackBar('يرجي تحديد طريقه الدفع');
              }
            } else if (index == 2) {
              _handleAddressSectionValidation(context);
            }
          },
          pageController: pageController,
          currentStepPage: currentStepPage,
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
        curve: Curves.bounceIn,
      );
    } else {
      valueNotifier.value = AutovalidateMode.always;
    }
  }

  void _processPayment(BuildContext context) {
    if (!AppConfig.hasPaypalCredentials) {
      context.showSnackBar('الدفع عبر PayPal غير مهيأ حاليًا');
      return;
    }
    final orderEntity = context.read<OrderEntity>();
    final PaypalPaymentEntity paypalPaymentEntity =
        PaypalPaymentEntity.fromEntity(orderEntity);
    AppLogs.infoLog(paypalPaymentEntity.toJson().toString());
    final addOrderCubit = context.read<OrderCubit>();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (BuildContext context) => PaypalCheckoutView(
              sandboxMode: true,
              clientId: AppConfig.paypalClientId,
              secretKey: AppConfig.paypalSecretKey,
              transactions: [paypalPaymentEntity.toJson()],
              note: 'Contact us for any questions on your order.',
              onSuccess: (Map params) async {
                context.pop();
                context.showSnackBar('تمت عملية الدفع بنجاح');
                AppLogs.successLog('onSuccess: $params');
                await addOrderCubit.addOrder(orderEntity: orderEntity);
              },
              onError: (error) {
                AppLogs.errorLog(error.toString());
                context.showSnackBar('لقد حدث خطأ أثناء عملية الدفع');
                context.pop();
              },
              onCancel: () {
                AppLogs.closeLog('cancelled:');
              },
            ),
      ),
    );
  }
}
