import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/widgets/custom_primary_app_bar.dart';
import 'package:fakahani/features/checkout/presentation/views/widgets/address_widget.dart';
import 'package:fakahani/features/checkout/presentation/views/widgets/custom_stepper_widget.dart';
import 'package:fakahani/features/checkout/presentation/views/widgets/payment_widget.dart';
import 'package:fakahani/features/checkout/presentation/views/widgets/revision_payment_widget.dart';
import 'package:fakahani/features/checkout/presentation/views/widgets/shipping_widgets.dart';
import 'package:fakahani/features/checkout/presentation/views/widgets/stepper_section_title_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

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