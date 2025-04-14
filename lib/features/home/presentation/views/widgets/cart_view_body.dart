import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/navigation_extension.dart';
import 'package:fakahani/core/helpers/extensions/responsive_size_extension.dart';
import 'package:fakahani/core/helpers/extensions/snack_bar_extension.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/routing/routes.dart';
import 'package:fakahani/core/widgets/custom_primary_app_bar.dart';
import 'package:fakahani/features/home/domain/entities/cart_item_entity.dart';
import 'package:fakahani/features/home/presentation/logic/cart_cubit/cart_cubit.dart';
import 'package:fakahani/features/home/presentation/logic/cart_cubit/cart_state.dart';
import 'package:fakahani/features/home/presentation/views/widgets/cart_checkout_button.dart';
import 'package:fakahani/features/home/presentation/views/widgets/cart_header.dart';
import 'package:fakahani/features/home/presentation/views/widgets/cart_list_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CartViewBody extends StatelessWidget {
  const CartViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CartCubit, CartState>(
      listener: (context, state) {
        if (state is CartIncreasedItem) {
          context.showSnackBar('تم زيادة المنتج');
        } else if (state is CartDecreasedItem) {
          context.showSnackBar('تم تقليل المنتج');
        } else if (state is CartCleared) {
          context.showSnackBar('تم حذف السلة');
        } else if (state is CartRemove) {
          context.showSnackBar('تم حذف المنتج');
        }
      },
      builder: (context, state) {
        if (state is CartFetched ||
            state is CartUpdated ||
            state is CartCleared ||
            state is CartRemove ||
            state is CartIncreasedItem ||
            state is CartDecreasedItem) {
          return Column(
            children: [
              CustomPrimaryAppBar(
                title: context.localization.cart_title,
                isTrailing: false,
                isLeading: false,
              ).hPadding(kPaddingDefaultHorizontal),

              Expanded(
                child: Stack(
                  children: [
                    CustomScrollView(
                      slivers: [
                        SliverToBoxAdapter(
                          child: CartHeader(
                            itemCount:
                                context
                                    .read<CartCubit>()
                                    .cartEntity
                                    .cartItems
                                    .length,
                          ),
                        ),
                        SliverToBoxAdapter(
                          child: verticalSpacing(kSpacingXLarge),
                        ),
                        CartListView(
                          cartItems:
                              context.read<CartCubit>().cartEntity.cartItems,
                        ),
                      ],
                    ).vPadding(kPaddingDefaultVertical),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: context.height * 0.05,
                      child: const CartCheckoutButton().hPadding(
                        kPaddingDefaultHorizontal,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        } else if (state is CartLoading) {
          return const Center(
            child: CircularProgressIndicator(),
          ); // عرض شاشة تحميل إذا كانت البيانات قيد التحميل
        } else {
          return const Center(child: Text('Something went wrong'));
        }
      },
    );
  }
}
