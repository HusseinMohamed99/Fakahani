import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/navigation_extension.dart';
import 'package:fakahani/core/helpers/extensions/snack_bar_extension.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/routing/routes.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/core/widgets/custom_button.dart';
import 'package:fakahani/features/home/data/model/product_attributes.dart';
import 'package:fakahani/features/home/presentation/logic/cart_cubit/cart_cubit.dart';
import 'package:fakahani/features/home/presentation/logic/cart_cubit/cart_state.dart';
import 'package:fakahani/features/home/presentation/views/widgets/cart_item_action_button.dart';
import 'package:fakahani/features/home/presentation/views/widgets/product_info_card.dart';
import 'package:fakahani/features/home/presentation/views/widgets/product_info_card_discription.dart';
import 'package:fakahani/features/home/presentation/views/widgets/review_widget.dart';
import 'package:fakahani/features/home/presentation/views/widgets/text_discription.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class ProductInfoDisplay extends StatelessWidget {
  const ProductInfoDisplay({super.key, required this.productEntity});
  final ProductEntity productEntity;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CartCubit, CartState>(
      listener: (context, state) {
        if (state is CartUpdated) {
          final message = context.localization.product_added_successfully;
          context.showSnackBar(message);
        } else if (state is CartCleared) {
          final message = context.localization.product_removed_successfully;
          context.showSnackBar(message);
        } else if (state is CartIncreasedItem) {
          context.showSnackBar('تم زيادة المنتج');
        } else if (state is CartDecreasedItem) {
          context.showSnackBar('تم تقليل المنتج');
        }
      },

      builder: (context, state) {
        final cartCubit = context.read<CartCubit>();
        final quantity = cartCubit.getQuantityOf(productEntity);

        return Column(
          spacing: kSpacingSmall.h,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProductInfoCardDiscription(
              productEntity: productEntity,
              quantity: quantity,
              increaseQuantity: () {
                final cartItem = cartCubit.cartEntity.getCartItem(
                  productEntity,
                );
                if (cartItem != null) {
                  cartCubit.increaseQuantity(cartItem);
                } else {
                  cartCubit.addProduct(productEntity);
                }
              },
              decreaseQuantity: () {
                final cartItem = cartCubit.cartEntity.getCartItem(
                  productEntity,
                );
                if (cartItem != null) {
                  cartCubit.decreaseQuantity(cartItem);
                }
              },
            ),
            ReviewWidget(productEntity: productEntity),
            TextDiscription(description: productEntity.description),
            verticalSpacing(kSpacingSmall),
            ProductInfoCard(productEntity: productEntity),
            verticalSpacing(kSpacingDefault),
            CustomButton(
              text: context.localization.add_to_cart,
              onPressed: () {
                cartCubit.addProduct(productEntity);
              },
            ),
          ],
        );
      },
    );
  }
}
