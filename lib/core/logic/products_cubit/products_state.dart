import 'package:fakahani/core/entities/catalog_category.dart';
import 'package:fakahani/core/entities/promo_banner.dart';
import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/features/home/domain/entities/weekly_basket.dart';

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
    this.baskets = const [],
    this.categories = const [],
    this.categoriesFailed = false,
    this.banners = const [],
  });
  final List<ProductEntity> products;
  final List<ProductEntity> bestSellingProducts;

  /// Stored weekly baskets; empty when the collection has
  /// none or could not be read (fallback is composed in UI
  /// logic from the catalogue, never an error screen).
  final List<WeeklyBasket> baskets;
  final List<CatalogCategory> categories;
  final bool categoriesFailed;

  /// Active admin promo banners; empty means the home screen
  /// shows the existing featured-offers banner instead.
  final List<PromoBanner> banners;
}

final class ProductsError extends ProductsState {
  ProductsError(this.message);
  final String message;
}

class ProductsReviewAdded extends ProductsState {}
