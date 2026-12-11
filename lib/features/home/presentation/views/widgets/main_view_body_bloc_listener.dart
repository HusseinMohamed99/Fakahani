import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/snack_bar_extension.dart';
import 'package:fakahani/features/home/presentation/logic/cart_cubit/cart_cubit.dart';
import 'package:fakahani/features/home/presentation/logic/cart_cubit/cart_state.dart';
import 'package:fakahani/features/home/presentation/views/widgets/main_view_body.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MainViewBodyBlocListener extends StatelessWidget {
  const MainViewBodyBlocListener({
    super.key,
    required this.currentViewIndex,
    this.onBrowseFromCart,
  });

  final int currentViewIndex;
  final VoidCallback? onBrowseFromCart;

  @override
  Widget build(BuildContext context) {
    return BlocListener<CartCubit, CartState>(
      listener: (context, state) {
        if (state is CartUpdated) {
          context.showSuccessSnackBar(
            context.localization.product_added_successfully,
          );
        }
        if (state is CartItemUpdated) {
          context.showSnackBar(
            context.localization.product_removed_successfully,
          );
        }
      },
      child: MainViewBody(
        currentViewIndex: currentViewIndex,
        onBrowseFromCart: onBrowseFromCart,
      ),
    );
  }
}
