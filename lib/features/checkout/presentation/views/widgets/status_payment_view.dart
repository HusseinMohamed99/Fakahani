import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/core/widgets/custom_button.dart';
import 'package:fakahani/core/widgets/custom_primary_app_bar.dart';
import 'package:fakahani/gen/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class StatusPaymentView extends StatelessWidget {
  const StatusPaymentView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: SafeArea(child: StatusPaymentBody()));
  }
}

class StatusPaymentBody extends StatelessWidget {
  const StatusPaymentBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CustomPrimaryAppBar(
          title: context.localization.payment,
          isTrailing: false,
          isLeading: false,
        ),
        const Spacer(),
        const CustomSuccessWidget(),
        const Spacer(flex: 3),
        CustomButton(text: 'تتبع الطلب', onPressed: () {}),
        verticalSpacing(kSpacingDefault),
        Text(
          'الرئيسية',
          textAlign: TextAlign.center,
          style: TextStyleManager.bold16(
            context: context,
            color: ColorManager.primaryGreen,
          ).copyWith(decoration: TextDecoration.underline),
        ),
        const Spacer(),
      ],
    ).allPadding(
      vPadding: kPaddingDefaultVertical,
      hPadding: kPaddingDefaultHorizontal,
    );
  }
}

class CustomSuccessWidget extends StatelessWidget {
  const CustomSuccessWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 154.w,
      height: 200.h,
      child: Column(
        children: [
          SvgPicture.asset(Assets.images.success, width: 154.w, height: 107.h),
          verticalSpacing(kSpacingXXLarge),
          Text(
            'تم بنجاح !',
            style: TextStyleManager.bold16(
              context: context,
              color: ColorManager.darkBlack,
            ),
          ),
          verticalSpacing(kSpacingSmall),
          Text(
            'رقم الطلب : 1245789663#',
            style: TextStyleManager.regular13(context: context),
          ),
        ],
      ),
    );
  }
}

class CustomFailedWidget extends StatelessWidget {
  const CustomFailedWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 154.w,
      height: 200.h,
      child: Column(
        children: [
          SvgPicture.asset(Assets.images.trash, width: 154.w, height: 107.h),
          verticalSpacing(kSpacingXXLarge),
          Text(
            'فشل !',
            style: TextStyleManager.bold16(
              context: context,
              color: ColorManager.darkBlack,
            ),
          ),
          verticalSpacing(kSpacingSmall),
          Text(
            'رقم الطلب : 1245789663#',
            style: TextStyleManager.regular13(context: context),
          ),
        ],
      ),
    );
  }
}
