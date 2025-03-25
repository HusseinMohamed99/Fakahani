import 'package:fakahani/core/helpers/constants/constants.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/features/checkout/domain/entities/order_entity.dart';
import 'package:fakahani/features/checkout/presentation/views/widgets/payment_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class OrderSummaryWidget extends StatelessWidget {
  const OrderSummaryWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final order = context.read<OrderEntity>();
    return PaymentItem(
      title: 'ملخص الطلب',
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'المجموع الفرعي :',
                style: TextStyleManager.regular13(
                  context: context,
                  color: ColorManager.darkGrey,
                ),
              ),
              Text(
                '${order.cartEntity.calculateTotalPrice()} جنيه',
                style: TextStyleManager.semiBold16(
                  context: context,
                  color: ColorManager.darkBlack,
                ),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                ' التوصيل :',
                style: TextStyleManager.regular13(
                  context: context,
                  color: ColorManager.darkGrey,
                ),
              ),
              Text(
                '${Constants.paymentFees} جنيه',
                style: TextStyleManager.semiBold16(
                  context: context,
                  color: ColorManager.darkGrey,
                ),
              ),
            ],
          ),
          const Divider(thickness: .5, color: Color(0xFFCACECE)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'الكلي',
                style: TextStyleManager.bold16(
                  context: context,
                  color: ColorManager.darkBlack,
                ),
              ),
              Text(
                '${order.cartEntity.calculateTotalPrice() + int.parse(Constants.paymentFees)} جنيه',
                style: TextStyleManager.bold16(
                  context: context,
                  color: ColorManager.darkBlack,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
