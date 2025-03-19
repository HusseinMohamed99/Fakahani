import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/core/widgets/custom_text_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AddressInputSection extends StatelessWidget {
  const AddressInputSection({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = TextEditingController();
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            spacing: kSpacingSmall.h,
            children: [
              verticalSpacing(kSpacingDefault),
              CustomTextFormField(
                hintText: context.localization.full_name,
                controller: controller,
              ),
              CustomTextFormField(
                hintText: context.localization.email,
                controller: controller,
                textInputType: TextInputType.emailAddress,
              ),
              CustomTextFormField(
                hintText: context.localization.phone_number,
                controller: controller,
                textInputType: TextInputType.phone,
              ),
              CustomTextFormField(
                hintText: context.localization.address,
                controller: controller,
                textInputType: TextInputType.streetAddress,
              ),
              CustomTextFormField(
                hintText: context.localization.city,
                controller: controller,
              ),
              CustomTextFormField(
                hintText: context.localization.floor_number,
                controller: controller,
                textInputType: TextInputType.number,
              ),
              CustomTextFormField(
                hintText: context.localization.house_number,
                controller: controller,
              ),
              Row(
                children: [
                  Switch.adaptive(value: true, onChanged: (v) {}),
                  Text(
                    context.localization.save_address,
                    style: TextStyleManager.semiBold13(context: context),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
