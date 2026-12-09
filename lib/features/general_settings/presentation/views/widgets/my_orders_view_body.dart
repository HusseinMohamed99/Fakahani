import 'package:fakahani/core/helpers/functions/get_user.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/features/checkout/presentation/logic/order_cubit/order_cubit.dart';
import 'package:fakahani/features/general_settings/presentation/views/widgets/my_orders_list_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyOrdersViewBody extends StatelessWidget {
  const MyOrdersViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        final userId = tryGetUserId();
        if (userId != null) {
          await context.read<OrderCubit>().fetchUserOrders(userId);
        }
      },
      child: const CustomScrollView(
        physics: AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: EdgeInsets.all(AppSpacing.md),
            sliver: MyOrdersListView(),
          ),
        ],
      ),
    );
  }
}
