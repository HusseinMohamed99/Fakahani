import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/snack_bar_extension.dart';
import 'package:fakahani/core/widgets/custom_loading_indicator.dart';
import 'package:fakahani/features/checkout/presentation/logic/order_cubit/add_order_cubit.dart';
import 'package:fakahani/features/checkout/presentation/logic/order_cubit/add_order_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AddOrderCubitBlocBuilder extends StatelessWidget {
  const AddOrderCubitBlocBuilder({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AddOrderCubit, AddOrderState>(
      listener: (context, state) {
        if (state is AddOrderSuccess) {
          context.showSnackBar('تمت إضافة الطلب بنجاح');
        }
        if (state is AddOrderFailure) {
          context.showSnackBar(state.errorMessage);
        }
      },
      builder: (context, state) {
        return LoadingIndicator(
          isLoading: state is AddOrderLoading,
          child: child,
        );
      },
    );
  }
}