import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/core/widgets/custom_text_form_field.dart';
import 'package:fakahani/features/checkout/domain/entities/order_entity.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AddressInputSection extends StatelessWidget {
  const AddressInputSection({
    super.key,
    required this.formKey,
    required this.valueListenable,
  });
  final GlobalKey<FormState> formKey;
  final ValueListenable<AutovalidateMode> valueListenable;
  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: ValueListenableBuilder<AutovalidateMode>(
            valueListenable: valueListenable,
            builder:
                (context, value, child) => Form(
                  key: formKey,
                  autovalidateMode: value,
                  child: Column(
                    spacing: kSpacingSmall.h,
                    children: [
                      verticalSpacing(kSpacingDefault),
                      CustomTextFormField(
                        hintText: context.localization.full_name,
                        textInputType: TextInputType.name,
                        textInputAction: TextInputAction.next,
                        onSaved: (value) {
                          context
                              .read<OrderEntity>()
                              .shippingAddressEntity!
                              .name = value;
                        },
                      ),
                      CustomTextFormField(
                        hintText: context.localization.email,
                        textInputType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        onSaved: (value) {
                          context
                              .read<OrderEntity>()
                              .shippingAddressEntity!
                              .email = value;
                        },
                      ),
                      CustomTextFormField(
                        hintText: context.localization.phone_number,
                        textInputType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        onSaved: (value) {
                          context
                              .read<OrderEntity>()
                              .shippingAddressEntity!
                              .phone = value;
                        },
                      ),
                      CustomTextFormField(
                        hintText: context.localization.address,
                        textInputType: TextInputType.streetAddress,
                        textInputAction: TextInputAction.next,
                        onSaved: (value) {
                          context
                              .read<OrderEntity>()
                              .shippingAddressEntity!
                              .address = value;
                        },
                      ),
                      CustomTextFormField(
                        hintText: context.localization.city,
                        textInputType: TextInputType.text,
                        textInputAction: TextInputAction.next,
                        onSaved: (value) {
                          context
                              .read<OrderEntity>()
                              .shippingAddressEntity!
                              .city = value;
                        },
                      ),
                      CustomTextFormField(
                        hintText: context.localization.floor_number,
                        textInputType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        onSaved: (value) {
                          context
                              .read<OrderEntity>()
                              .shippingAddressEntity!
                              .floar = value;
                        },
                      ),
                      CustomTextFormField(
                        hintText: context.localization.house_number,
                        textInputType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        onSaved: (value) {
                          context
                              .read<OrderEntity>()
                              .shippingAddressEntity!
                              .floarDetails = value;
                        },
                      ),
                    ],
                  ),
                ),
          ),
        ),
      ],
    );
  }
}
