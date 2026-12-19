import 'package:fakahani/core/di/dependency_injection.dart';
import 'package:fakahani/core/logic/products_cubit/products_cubit.dart';
import 'package:fakahani/core/logic/products_cubit/products_state.dart';
import 'package:fakahani/features/home/domain/repos/cart_repo.dart';
import 'package:fakahani/features/home/presentation/logic/cart_cubit/cart_cubit.dart';
import 'package:fakahani/features/home/presentation/views/products_details_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Opens a product from a shared deep link
/// (fakahani://product/<CODE>): loads the catalogue, finds the
/// product by code/id and shows its details; honest not-found
/// state otherwise.
class DeepLinkProductView extends StatelessWidget {
  const DeepLinkProductView({super.key, required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return BlocProvider(
      create: (_) => getIt<ProductsCubit>()..getProducts(),
      child: BlocBuilder<ProductsCubit, ProductsState>(
        builder: (context, state) {
          if (state is ProductsSuccess) {
            final matches = state.products.where(
              (p) => p.code.toUpperCase() == code.toUpperCase() || p.id == code,
            );
            if (matches.isNotEmpty) {
              return MultiBlocProvider(
                providers: [
                  BlocProvider(
                    create: (_) => CartCubit(getIt<CartRepo>())..fetchCart(),
                  ),
                  BlocProvider(create: (_) => getIt<ProductsCubit>()),
                ],
                child: ProductsDetailsView(productEntity: matches.first),
              );
            }
            return _message(
              context,
              isArabic
                  ? 'المنتج ده مش موجود أو اتشال من الكتالوج.'
                  : 'This product is not in the catalogue anymore.',
            );
          }
          if (state is ProductsError) {
            return _message(
              context,
              isArabic
                  ? 'ما قدرناش نحمّل المنتج، جرّب تاني.'
                  : 'Could not load the product, please retry.',
            );
          }
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        },
      ),
    );
  }

  Widget _message(BuildContext context, String text) {
    return Scaffold(
      appBar: AppBar(title: const Text('فاكهاني')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(text, textAlign: TextAlign.center),
        ),
      ),
    );
  }
}
