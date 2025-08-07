import 'package:fakahani/core/helpers/extensions/responsive_size_extension.dart';
import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/features/checkout/domain/entities/order_preview_entity.dart';
import 'package:fakahani/features/checkout/presentation/logic/order_cubit/order_cubit.dart';
import 'package:fakahani/gen/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class MyOrderItem extends StatefulWidget {
  const MyOrderItem({
    super.key,
    required this.order,
    required this.productIndex,
  });

  final OrderPreviewEntity order;
  final int productIndex;

  @override
  State<MyOrderItem> createState() => _MyOrderItemState();
}

class _MyOrderItemState extends State<MyOrderItem> {
  bool isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
 
    return Column(
      children: [
        Container(
          width: context.width,
          decoration: const BoxDecoration(
            color: ColorManager.secondaryBackground,
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 16.h),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Box Icon
              Container(
                width: 66,
                height: 66,
                decoration: const ShapeDecoration(
                  color: ColorManager.notificationShape,
                  shape: OvalBorder(),
                ),
                child: Center(
                  child: SvgPicture.asset(
                    Assets.images.boxing,
                    width: 30.w,
                    height: 30.h,
                  ),
                ),
              ),
              const SizedBox(width: 15),
              // Order Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'طلب رقم: ${order.orderId}#',
                      style: TextStyleManager.bold13(
                        context: context,
                        color: ColorManager.darkBlack,
                      ),
                    ),
                    Text(
                      'تم الطلب : ${order.date.toIso8601String().split('T').first}',
                      style: TextStyleManager.regular11(
                        context: context,
                        color: ColorManager.mediumGrey,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: 'عدد الطلبات : ',
                                style: TextStyleManager.regular13(
                                  context: context,
                                  color: ColorManager.mediumGrey,
                                ),
                              ),
                              TextSpan(
                                text:
                                    '${order.orderProducts[widget.productIndex].quantity}',
                                style: TextStyleManager.bold13(
                                  context: context,
                                  color: ColorManager.darkBlack,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${order.totalPrice} جنية',
                          style: TextStyleManager.bold13(
                            context: context,
                            color: ColorManager.darkBlack,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Toggle Arrow
              GestureDetector(
                onTap: () {
                  setState(() {
                    isExpanded = !isExpanded;
                  });
                },
                child: SvgPicture.asset(
                  isExpanded
                      ? Assets.images.arrowDown
                      : Assets.images.arrowDown,
                  width: 20.w,
                  height: 20.h,
                ),
              ),
            ],
          ),
        ),

        // Expanded tracking section
        if (isExpanded)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 10.h),
            child: Column(
              children: [
                const Divider(),
                _buildTrackingStep(
                  'تتبع الطلب',
                  order.date.toIso8601String().split('T').first,
                  true,
                ),
                _buildTrackingStep(
                  'قبول الطلب',
                  order.date.add(const Duration(days: 1)).toIso8601String().split('T').first,
                  true,
                ),
                _buildTrackingStep(
                  'تم شحن الطلب',
                  order.date.add(const Duration(days: 5)).toIso8601String().split('T').first,
                  true,
                ),
                _buildTrackingStep('خرج للتوصيل', order.status, false),
                _buildTrackingStep('تم تسليم', 'تم التسليم', false),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildTrackingStep(String title, String date, bool isDone) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 10,
              height: 10,
              margin: const EdgeInsets.only(top: 4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color:
                    isDone ? ColorManager.primaryGreen : ColorManager.lightGrey,
              ),
            ),
            Container(
              width: 2,
              height: 40,
              color:
                  isDone ? ColorManager.primaryGreen : ColorManager.lightGrey,
            ),
          ],
        ),
        const SizedBox(width: 10),
        //TODO: نحوله الى ROW
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              textAlign: TextAlign.start,
              style: TextStyleManager.bold13(
                context: context,
                color: ColorManager.darkBlack,
              ),
            ),
            Text(
              date,
              textAlign: TextAlign.start,
              style: TextStyleManager.regular11(
                context: context,
                color: ColorManager.mediumGrey,
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ],
    );
  }
}
