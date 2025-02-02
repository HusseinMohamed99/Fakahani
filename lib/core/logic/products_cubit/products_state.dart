import 'package:fakahani/core/entities/product_entity.dart';

abstract class ProductsState {}

final class ProductsInitial extends ProductsState {}

final class ProductsLoading extends ProductsState {}

final class ProductsLoaded extends ProductsState {
  ProductsLoaded(this.products);
  final List<ProductEntity> products;
}

final class ProductsError extends ProductsState {
  ProductsError(this.message);
  final String message;
}
