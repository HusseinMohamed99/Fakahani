import 'package:fakahani/core/entities/product_entity.dart';

abstract class ProductsState {}

final class ProductsInitial extends ProductsState {}

final class ProductsLoading extends ProductsState {}

final class ProductsSuccess extends ProductsState {
  ProductsSuccess(this.products);
  final List<ProductEntity> products;
}

/// Home screen data: the full catalogue (categories, offers,
/// filtering) plus the server-ordered best-selling slice.
/// [bestSellingProducts] is empty when that query fails, so
/// the home screen hides the section instead of inventing it.
final class HomeProductsSuccess extends ProductsState {
  HomeProductsSuccess({
    required this.products,
    required this.bestSellingProducts,
  });
  final List<ProductEntity> products;
  final List<ProductEntity> bestSellingProducts;
}

final class ProductsError extends ProductsState {
  ProductsError(this.message);
  final String message;
}

class ProductsReviewAdded extends ProductsState {}
