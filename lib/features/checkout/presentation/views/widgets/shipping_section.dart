import 'package:fakahani/core/helpers/extensions/responsive_size_extension.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/features/checkout/domain/entities/order_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ShippingSection extends StatefulWidget {
  const ShippingSection({super.key});

  @override
  State<ShippingSection> createState() => _ShippingSectionState();
}

class _ShippingSectionState extends State<ShippingSection>
    with AutomaticKeepAliveClientMixin {
  int selectedIndex = -1;
  @override
  Widget build(BuildContext context) {
    super.build(context);
    final orderEntity = context.read<OrderEntity>();
    return Column(
      children: [
        verticalSpacing(kSpacingXLarge),
        ShippingItem(
          title: 'الدفع عند الاستلام',
          subTitle: 'التسليم من المكان',
          price: (orderEntity.cartEntity.calculateTotalPrice() + 60).toString(),
          isSelected: selectedIndex == 0,
          onTap: () {
            selectedIndex = 0;
            setState(() {});
            orderEntity.payWithCash = true;
          },
        ),
        verticalSpacing(kSpacingDefault),
        ShippingItem(
          title: 'الدفع اونلاين',
          subTitle: 'يرجي تحديد طريقه الدفع',
          price: orderEntity.cartEntity.calculateTotalPrice().toString(),
          isSelected: selectedIndex == 1,
          onTap: () {
            selectedIndex = 1;
            setState(() {});
            orderEntity.payWithCash = false;
          },
        ),
      ],
    );
  }

  @override
  bool get wantKeepAlive => true;
}

class ShippingItem extends StatelessWidget {
  const ShippingItem({
    super.key,
    required this.title,
    required this.subTitle,
    required this.price,
    required this.isSelected,
    required this.onTap,
  });
  final String title, subTitle, price;
  final bool isSelected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: context.width,
        padding: EdgeInsets.symmetric(
          vertical: kPaddingDefaultVertical.h,
          horizontal: kPaddingDefaultHorizontal.h,
        ),
        clipBehavior: Clip.antiAlias,
        decoration: ShapeDecoration(
          color: ColorManager.transparentGreen,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
            side: BorderSide(
              color:
                  isSelected
                      ? ColorManager.primaryGreen
                      : ColorManager.transparentGreen,
            ),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: kSpacingSmaller.w,
          children: [
            isSelected
                ? const ActiveShippingItemDot()
                : const InActiveShippingItemDot(),
            Expanded(
              child: Row(
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: kSpacingSmaller.h,
                    children: [
                      Text(
                        title,
                        style: TextStyleManager.semiBold13(
                          context: context,
                          color: ColorManager.darkBlack,
                        ),
                      ),
                      Text(
                        subTitle,
                        textAlign: TextAlign.right,
                        style: TextStyleManager.regular13(context: context),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    '$price جنيه',
                    textAlign: TextAlign.end,
                    style: TextStyleManager.bold13(
                      context: context,
                      color: ColorManager.primaryGreen,
                    ),
                  ),
                ],
              ).onlyPadding(
                leftPadding: kPaddingSmallHorizontal,
                rightPadding: kPaddingSmallHorizontal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ActiveShippingItemDot extends StatelessWidget {
  const ActiveShippingItemDot({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 18,
      height: 18,
      decoration: const ShapeDecoration(
        color: ColorManager.primaryGreen,
        shape: OvalBorder(
          side: BorderSide(width: 4, color: ColorManager.pureWhite),
        ),
      ),
    );
  }
}

class InActiveShippingItemDot extends StatelessWidget {
  const InActiveShippingItemDot({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 18.w,
      height: 18.h,
      decoration: const ShapeDecoration(
        shape: OvalBorder(side: BorderSide(color: ColorManager.mediumGrey)),
      ),
    );
  }
}
