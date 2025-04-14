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

// class CartViewBody extends StatelessWidget {
//   const CartViewBody({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         CustomPrimaryAppBar(
//           title: context.localization.cart_title,
//           isTrailing: false,
//           isLeading: false,
//         ).hPadding(kPaddingDefaultHorizontal),

//         Expanded(
//           child: Stack(
//             children: [
//               CustomScrollView(
//                 slivers: [
//                   SliverToBoxAdapter(
//                     child: CartHeader(
//                       itemCount:
//                           context.watch<CartCubit>().cartEntity.cartItems.length,
//                     ),
//                   ),
//                   SliverToBoxAdapter(child: verticalSpacing(kSpacingXLarge)),
//                   CartListView(
//                     cartItems: context.watch<CartCubit>().cartEntity.cartItems,
//                   ),
//                 ],
//               ).vPadding(kPaddingDefaultVertical),
//               Positioned(
//                 left: 0,
//                 right: 0,
//                 bottom: context.height * 0.05,
//                 child: const CartCheckoutButton().hPadding(
//                   kPaddingDefaultHorizontal,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
// }

class CartViewBody extends StatelessWidget {
  const CartViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CartCubit, CartState>(
      listener: (context, state) {
        if (state is CartUpdated) {
          // يمكنك هنا إضافة أي منطق أو إشعارات عند تحديث السلة
        }
      },
      builder: (context, state) {
        if (state is CartFetched) {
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
                                    .watch<CartCubit>()
                                    .cartEntity
                                    .cartItems
                                    .length,
                          ),
                        ),
                        SliverToBoxAdapter(
                          child: verticalSpacing(kSpacingXLarge),
                        ),
                        SliverToBoxAdapter(
                          child: CartListView(
                            cartItems:
                                context.watch<CartCubit>().cartEntity.cartItems,
                          ),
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
          return Center(
            child: CircularProgressIndicator(),
          ); // عرض شاشة تحميل إذا كانت البيانات قيد التحميل
        } else {
          return Center(child: Text("Something went wrong"));
        }
      },
    );
  }
}

class CartListView extends StatelessWidget {
  final List<CartItemEntity> cartItems;

  const CartListView({super.key, required this.cartItems});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: context.height * 0.5,
      child: ListView.builder(
        itemCount: cartItems.length,
        itemBuilder: (context, index) {
          final cartItem = cartItems[index];
          return ListTile(
            title: Text(cartItem.productEntity.name), // اسم المنتج
            subtitle: Text("Price: ${cartItem.productEntity.price}"), // عرض السعر
            trailing: Text("Qty: ${cartItem.quantity}"), // عرض الكمية
            onTap: () {
              // هنا ممكن تضيف أي منطق إضافي، مثل زيادة أو تقليل الكمية
            },
          );
        },
      ),
    );
  }
}
