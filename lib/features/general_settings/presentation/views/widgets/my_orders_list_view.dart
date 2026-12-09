import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/functions/get_user.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/widgets/app_state_view.dart';
import 'package:fakahani/features/checkout/presentation/logic/order_cubit/order_cubit.dart';
import 'package:fakahani/features/checkout/presentation/logic/order_cubit/order_state.dart';
import 'package:fakahani/features/general_settings/presentation/views/widgets/my_order_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyOrdersListView extends StatelessWidget {
  const MyOrdersListView({super.key});

  @override
  Widget build(BuildContext context) {
    final localization = context.localization;
    return BlocBuilder<OrderCubit, OrderState>(
      builder: (context, state) {
        if (state is OrdersLoading || state is OrderInitial) {
          return const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (state is OrdersError) {
          return SliverFillRemaining(
            hasScrollBody: false,
            child: AppStateView.error(
              title: localization.orders_load_failed,
              message: localization.something_went_wrong,
              actionLabel: localization.retry,
              onAction: () {
                final userId = tryGetUserId();
                if (userId != null) {
                  context.read<OrderCubit>().watchUserOrders(userId);
                }
              },
            ),
          );
        }
        if (state is OrdersLoaded) {
          if (state.orders.isEmpty) {
            return SliverFillRemaining(
              hasScrollBody: false,
              child: AppStateView.empty(
                title: localization.no_orders,
                message: localization.no_orders_message,
                icon: Icons.receipt_long_outlined,
              ),
            );
          }
          return SliverList.separated(
            itemCount: state.orders.length,
            itemBuilder: (context, index) =>
                MyOrderItem(order: state.orders[index]),
            separatorBuilder: (context, index) => Gaps.h12,
          );
        }
        return const SliverToBoxAdapter(child: SizedBox.shrink());
      },
    );
  }
}
