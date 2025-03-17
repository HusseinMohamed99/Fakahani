import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/core/widgets/custom_button.dart';
import 'package:fakahani/features/checkout/presentation/views/widgets/address_widget.dart';
import 'package:fakahani/features/checkout/presentation/views/widgets/custom_stepper_style.dart';
import 'package:fakahani/features/checkout/presentation/views/widgets/payment_widget.dart';
import 'package:fakahani/features/checkout/presentation/views/widgets/revision_payment_widget.dart';
import 'package:fakahani/features/checkout/presentation/views/widgets/shipping_widgets.dart';
import 'package:fakahani/features/checkout/presentation/views/widgets/stepper_section_title_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomStepperWidget extends StatefulWidget {
  const CustomStepperWidget({super.key});

  @override
  State<CustomStepperWidget> createState() => _CustomStepperWidgetState();
}

class _CustomStepperWidgetState extends State<CustomStepperWidget> {
  int _currentStep = 0;

  Widget controlsBuilder(
    BuildContext context,
    ControlsDetails controlsDetails,
  ) {
    return CustomButton(
      onPressed: () {
        controlsDetails.onStepContinue!();
      },
      text: context.localization.next,
    ).vPadding(kPaddingXLargeVertical);
  }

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

  List<Step> _steps(BuildContext context) {
    return [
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
  }

  StepState _stepState(int step) {
    if (_currentStep == step) {
      return StepState.editing;
    } else if (_currentStep > step) {
      return StepState.complete;
    } else {
      return StepState.disabled;
    }
  }

  Widget _buildStepIcon(int index, StepState state) {
    if (state == StepState.editing) {
      return const StepperStyle(icon: Icons.edit);
    } else if (state == StepState.complete) {
      return const StepperStyle(icon: Icons.check);
    } else {
      return Container(
        width: 20.w,
        height: 20.h,
        decoration: const ShapeDecoration(
          color: Color(0xFFF2F3F3),
          shape: OvalBorder(),
        ),
        child: Center(
          child: Text(
            (index + 1).toString(),
            style: TextStyleManager.semiBold13(
              context: context,
              color: ColorManager.darkBlack,
            ),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stepper(
      type: StepperType.horizontal, // Horizontal layout
      currentStep: _currentStep,
      onStepContinue: _onStepContinue,
      onStepCancel: _onStepCancel,
      onStepTapped: _onStepTapped,
      steps: _steps(context),
      controlsBuilder: controlsBuilder,
      stepIconBuilder: _buildStepIcon,
    );
  }
}
