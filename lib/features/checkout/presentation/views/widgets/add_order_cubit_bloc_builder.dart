import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/snack_bar_extension.dart';
import 'package:fakahani/core/widgets/app_button.dart';
import 'package:fakahani/core/widgets/custom_loading_indicator.dart';
import 'package:fakahani/features/checkout/presentation/logic/order_cubit/order_cubit.dart';
import 'package:fakahani/features/checkout/presentation/logic/order_cubit/order_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Success/failure handling for placing an order: a success
/// dialog that returns to the shop, a failure snackbar that
/// keeps the user on the summary to retry.
class AddOrderCubitBlocBuilder extends StatelessWidget {
  const AddOrderCubitBlocBuilder({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<OrderCubit, OrderState>(
      listener: (context, state) {
        if (state is AddOrderSuccess) {
          _showSuccess(context);
        } else if (state is AddOrderFailure) {
          context.showSnackBar(
            '${context.localization.order_failed}: ${state.errorMessage}',
          );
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

  Future<void> _showSuccess(BuildContext context) async {
    final localization = context.localization;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.check_circle_outline, size: 48),
        title: Text(localization.order_success),
        content: Text(localization.order_success_message),
        actions: [
          AppButton.primary(
            label: localization.shop_now,
            fullWidth: false,
            onPressed: () => Navigator.of(dialogContext).pop(),
          ),
        ],
      ),
    );
    if (context.mounted) Navigator.of(context).pop();
  }
}
