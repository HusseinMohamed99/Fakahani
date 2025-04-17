import 'package:fakahani/core/di/dependency_injection.dart';
import 'package:fakahani/core/helpers/functions/get_user.dart';
import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/features/checkout/presentation/logic/order_cubit/order_cubit.dart';
import 'package:fakahani/features/checkout/presentation/logic/order_cubit/order_state.dart';
import 'package:fakahani/features/general_settings/presentation/views/widgets/my_order_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyOrdersListView extends StatelessWidget {
  const MyOrdersListView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OrderCubit, OrderState>(
      builder: (context, state) {
        if (state is OrdersLoading) {
          return const SliverToBoxAdapter(
            child: Center(
              child: CircularProgressIndicator(),
            ), // Wrap in SliverToBoxAdapter
          );
        } else if (state is OrdersLoaded) {
          return SliverList.separated(
            itemCount: state.orders.length,
            itemBuilder: (context, index) {
             
              return MyOrderItem(
                order: state.orders[index],
                productIndex: index,
              );
            },
            separatorBuilder: (context, index) {
              return verticalSpacing(kSpacingSmall);
            },
          );
        } else if (state is OrdersError) {
          return SliverToBoxAdapter(
            child: Center(
              child: Text(state.message),
            ), // Handle error in a box adapter
          );
        }
        return const SliverToBoxAdapter(
          child: SizedBox.shrink(),
        ); // Return an empty widget if no state
      },
    );
  }
}
