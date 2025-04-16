import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/logic/products_cubit/products_cubit.dart';
import 'package:fakahani/core/widgets/fruit_item.dart';
import 'package:fakahani/features/home/presentation/logic/cart_cubit/cart_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ProductsGridView extends StatelessWidget {
  const ProductsGridView({
    super.key,
    required this.products,
    this.isFavorite = false,
  });

  final List<ProductEntity> products;
  final bool? isFavorite;

  @override
  Widget build(BuildContext context) {
    return SliverGrid.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 163 / 214,
        crossAxisSpacing: kSpacingDefault.w,
        mainAxisSpacing: kSpacingSmall.h,
      ),
      itemBuilder: (context, index) {
        return FruitItem(
          addFavoriteFunction: () {
            context.read<ProductsCubit>().toggleFavorite(products[index]);
            if (isFavorite == true) {
              context.read<ProductsCubit>().fetchWishlist(); 
            }
          },
          productEntity: products[index],
          index: index,
          addCartFunction: isFavorite == false
              ? () {
            context.read<CartCubit>().addProduct(products[index]);
          }
              : null,
        );
      },
      itemCount: products.length,
    );
  }
}
