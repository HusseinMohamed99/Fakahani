import 'package:fakahani/core/di/dependency_injection.dart';
import 'package:fakahani/features/home/domain/repos/cart_repo.dart';
import 'package:fakahani/features/home/presentation/logic/cart_cubit/cart_cubit.dart';
import 'package:fakahani/features/home/presentation/logic/cart_item_cubit/cart_item_cubit.dart';
import 'package:fakahani/features/home/presentation/views/widgets/cart_view_body.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CartView extends StatelessWidget {
  const CartView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => CartCubit(
       getIt<CartRepo>(),
      )..fetchCart(),
      child: const CartViewBody(),
    );
  }
}
