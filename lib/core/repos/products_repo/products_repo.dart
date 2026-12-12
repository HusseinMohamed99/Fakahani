import 'package:fakahani/core/entities/catalog_category.dart';
import 'package:fakahani/core/entities/promo_banner.dart';
import 'package:dartz/dartz.dart';
import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/entities/review_entity.dart';
import 'package:fakahani/core/networking/errors/failures.dart';
import 'package:fakahani/features/home/domain/entities/weekly_basket.dart';

abstract class ProductsRepo {
  Future<Either<Failure, List<CatalogCategory>>> getCategories();
  Future<Either<Failure, List<ProductEntity>>> getProducts();
  Future<Either<Failure, List<ProductEntity>>> getBestSellingProducts();
  Future<Either<Failure, void>> addReviewToProduct(
    String productId,
    ReviewEntity review,
  );
  Future<void> updateFavoriteStatus({
    required String productId,
    required bool isFavorite,
  });
  Future<Either<Failure, List<ProductEntity>>> getWishlist();

  /// Predefined weekly baskets from the Firestore `baskets`
  /// collection; empty when none are stored (the home screen
  /// then composes a fallback from the real catalogue).
  Future<Either<Failure, List<WeeklyBasket>>> getWeeklyBaskets() async =>
      right(const []);

  /// Active admin promo banners (Stage 4); empty when none
  /// are stored or readable — the home screen then falls
  /// back to the featured-offers banner.
  Future<Either<Failure, List<PromoBanner>>> getBanners() async =>
      right(const []);
}
