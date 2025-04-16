import 'package:dartz/dartz.dart';
import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/entities/review_entity.dart';
import 'package:fakahani/core/networking/errors/failures.dart';

abstract class ProductsRepo {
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
}
