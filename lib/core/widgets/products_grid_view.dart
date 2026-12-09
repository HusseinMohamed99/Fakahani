import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/helpers/extensions/navigation_extension.dart';
import 'package:fakahani/core/logic/products_cubit/products_cubit.dart';
import 'package:fakahani/core/routing/routes.dart';
import 'package:fakahani/core/widgets/product_grid_skeleton.dart';
import 'package:fakahani/core/widgets/storefront_product_card.dart';
import 'package:fakahani/features/home/presentation/logic/cart_cubit/cart_cubit.dart';
import 'package:fakahani/features/home/presentation/logic/cart_cubit/cart_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Product grid of identity cards. The quantity counter on
/// each card is synced to [CartCubit], so adding from home,
/// search, best selling, or the wishlist all stay consistent.
/// Requires [CartCubit] and [ProductsCubit] above it.
class ProductsGridView extends StatelessWidget {
  const ProductsGridView({
    super.key,
    required this.products,
    this.isFavorite = false,
  });

  final List<ProductEntity> products;

  /// Kept for the wishlist call site: after un-favoriting a
  /// product there, the wishlist is refetched so it leaves
  /// the grid.
  final bool? isFavorite;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
      builder: (context, cartState) {
        final cartCubit = context.read<CartCubit>();
        return SliverGrid.builder(
          gridDelegate: ProductGridLayout.delegate,
          itemCount: products.length,
          itemBuilder: (context, index) {
            final product = products[index];
            return StorefrontProductCard(
              product: product,
              quantity: cartCubit.getQuantityOf(product),
              onTap: () {
                context.pushNamed(
                  Routes.productDetailsView,
                  arguments: product,
                );
              },
              onAdd: () => cartCubit.addProduct(product),
              onIncrement: () {
                final item = cartCubit.cartEntity.getCartItem(product);
                if (item != null) cartCubit.increaseQuantity(item);
              },
              onDecrement: () {
                final item = cartCubit.cartEntity.getCartItem(product);
                if (item != null) cartCubit.decreaseQuantity(item);
              },
              onFavorite: () {
                context.read<ProductsCubit>().toggleFavorite(product);
                if (isFavorite == true) {
                  context.read<ProductsCubit>().fetchWishlist();
                }
              },
            );
          },
        );
      },
    );
  }
}

/// Non-sliver twin of [ProductsGridView] for plain grids
/// (search results). Same card wiring.
class ProductsGrid extends StatelessWidget {
  const ProductsGrid({
    super.key,
    required this.products,
    this.onFavorite,
  });

  final List<ProductEntity> products;

  /// Overrides the default favorite handling, for screens
  /// whose list does not live in [ProductsCubit] (search).
  final ValueChanged<ProductEntity>? onFavorite;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
      builder: (context, cartState) {
        final cartCubit = context.read<CartCubit>();
        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: ProductGridLayout.delegate,
          itemCount: products.length,
          itemBuilder: (context, index) {
            final product = products[index];
            return StorefrontProductCard(
              product: product,
              quantity: cartCubit.getQuantityOf(product),
              onTap: () {
                context.pushNamed(
                  Routes.productDetailsView,
                  arguments: product,
                );
              },
              onAdd: () => cartCubit.addProduct(product),
              onIncrement: () {
                final item = cartCubit.cartEntity.getCartItem(product);
                if (item != null) cartCubit.increaseQuantity(item);
              },
              onDecrement: () {
                final item = cartCubit.cartEntity.getCartItem(product);
                if (item != null) cartCubit.decreaseQuantity(item);
              },
              onFavorite: () {
                if (onFavorite != null) {
                  onFavorite!(product);
                } else {
                  context.read<ProductsCubit>().toggleFavorite(product);
                }
              },
            );
          },
        );
      },
    );
  }
}

