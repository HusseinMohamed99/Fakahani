import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/core/widgets/custom_action_button.dart';
import 'package:fakahani/core/widgets/custom_cached_network_image.dart';
import 'package:fakahani/features/home/presentation/views/widgets/cart_item_action_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ProductsDetailsViewBody extends StatelessWidget {
  const ProductsDetailsViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        const SliverToBoxAdapter(
          child: CustomCachedNetworkImageWidget(imageURL: ''),
        ),
        SliverToBoxAdapter(
          child: Row(
            children: [
              Column(
                children: [
                  Text(
                    'بطيخ',
                    textAlign: TextAlign.right,
                    style: TextStyleManager.semiBold13(
                      context: context,
                    ).copyWith(color: ColorManager.darkBlack),
                  ),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '20 EGP',
                          style: TextStyleManager.bold13(
                            context: context,
                          ).copyWith(color: ColorManager.vibrantOrange),
                        ),
                        TextSpan(
                          text: ' / ',
                          style: TextStyleManager.semiBold13(
                            context: context,
                          ).copyWith(color: ColorManager.softOrange),
                        ),
                        TextSpan(
                          text: context.localization.kilo,
                          style: TextStyleManager.semiBold13(
                            context: context,
                          ).copyWith(color: ColorManager.softOrange),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.right,
                  ),
                ],
              ),
              const Spacer(),
              CustomShoppingActionButton(
                icon: Icons.add,
                onPressed: () {
                  // context.read<CartCubit>().addProduct(productEntity);
                }, color: ColorManager.primaryGreen, iconColor: ColorManager.pureWhite,
              ), Text(
               '7',
                textAlign: TextAlign.center,
                style: TextStyleManager.bold16(
                  context: context,
                ).copyWith(color: ColorManager.darkBlack),
              ).hPadding(kPaddingDefaultHorizontal),  CustomShoppingActionButton(
                 iconColor: ColorManager.darkGrey,
                icon: Icons.remove,
                color: ColorManager.lighterBlue,
                onPressed: () {
                  // context.read<CartCubit>().addProduct(productEntity);
                }, 
              ),
            ],
          ),
        ),
      ],
    ).allPadding(
      vPadding: kPaddingDefaultVertical.h,
      hPadding: kPaddingDefaultHorizontal.w,
    );
  }
}
