import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/widgets/custom_button.dart';
import 'package:fakahani/core/widgets/custom_primary_app_bar.dart';
import 'package:fakahani/features/checkout/presentation/views/widgets/address_widget.dart';
import 'package:fakahani/features/checkout/presentation/views/widgets/payment_widget.dart';
import 'package:fakahani/features/checkout/presentation/views/widgets/revision_payment_widget.dart';
import 'package:fakahani/features/checkout/presentation/views/widgets/shipping_widgets.dart';
import 'package:fakahani/features/checkout/presentation/views/widgets/stepper_section_title_widget.dart';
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
        const Expanded(child: CustomStepperWidget()),
      ],
    );
  }
}

class CustomStepperWidget extends StatefulWidget {
  const CustomStepperWidget({super.key});

  @override
  State<CustomStepperWidget> createState() => _CustomStepperWidgetState();
}

class _CustomStepperWidgetState extends State<CustomStepperWidget> {
  int _currentStep = 0;
  void _onStepContinue() {
    if (_currentStep < _steps(context).length - 1) {
      setState(() {
        _currentStep++;
      });
    }
  }

  void _onStepCancel() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
    }
  }

  void _onStepTapped(int index) {
    setState(() {
      _currentStep = index;
    });
  }

  Widget controlsBuilder(
    BuildContext context,
    ControlsDetails controlsDetails,
  ) {
    return CustomButton(
      text: context.localization.skip,
      onPressed: _onStepContinue,
    ).vPadding(kPaddingLargeVertical);
  }

  _steps(BuildContext context) => [
    Step(
      isActive: _currentStep == 0,
      state: _stepState(0),
      title: StepperSectionTitle(
        title: context.localization.shipping,
        isActive: _currentStep == 0,
      ),
      content: const ShippingWidget(),
    ),
    Step(
      isActive: _currentStep == 1,
      state: _stepState(1),
      title: StepperSectionTitle(
        title: context.localization.address,
        isActive: _currentStep == 1,
      ),
      content: const AddressWidget(),
    ),
    Step(
      isActive: _currentStep == 2,
      state: _stepState(2),
      title: StepperSectionTitle(
        title: context.localization.payment,
        isActive: _currentStep == 2,
      ),
      content: const PaymentWidget(),
    ),
    Step(
      isActive: _currentStep == 3,
      state: _stepState(3),
      title: StepperSectionTitle(
        title: context.localization.revision,
        isActive: _currentStep == 3,
      ),
      content: const RevisionPaymentWidget(),
    ),
  ];
  StepState _stepState(int step) {
    if (_currentStep == step) {
      return StepState.editing;
    } else if (_currentStep > step) {
      return StepState.complete;
    } else {
      return StepState.disabled;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stepper(
      type: StepperType.horizontal,
      controlsBuilder: controlsBuilder,
      currentStep: _currentStep,
      steps: _steps(context),
      onStepContinue: _onStepContinue,
      onStepCancel: _onStepCancel,
      onStepTapped: _onStepTapped,
    );
  }
}
