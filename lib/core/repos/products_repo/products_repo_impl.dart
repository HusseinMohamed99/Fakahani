import 'package:dartz/dartz.dart';
import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/entities/review_entity.dart';
import 'package:fakahani/core/helpers/constants/firebase_endpoints.dart';
import 'package:fakahani/core/helpers/constants/firebase_keys.dart';
import 'package:fakahani/core/models/product_model.dart';
import 'package:fakahani/core/networking/errors/failures.dart';
import 'package:fakahani/core/networking/firebase/database_service.dart';
import 'package:fakahani/core/repos/products_repo/products_repo.dart';
import 'package:fakahani/features/home/domain/entities/weekly_basket.dart';

class ProductsRepoImpl extends ProductsRepo {
  ProductsRepoImpl(this.databaseServices);

  final DatabaseServices databaseServices;
  @override
  Future<Either<Failure, List<ProductEntity>>> getBestSellingProducts() async {
    try {
      final data =
          await databaseServices.getData(
                path: FirebaseEndpoints.getProducts,
                query: {
                  FirebaseKeys.limit: 10,
                  FirebaseKeys.orderBy: 'sellingCount',
                  FirebaseKeys.descending: true,
                },
              )
              as List<Map<String, dynamic>>;
      final List<ProductEntity> products = data
          .map((e) => ProductModel.fromJson(e).toEntity())
          .where((ProductEntity product) => product.isActive)
          .toList();
      return right(products);
    } catch (e) {
      return left(ServerFailure('Error: $e'));
    }
  }

  @override
  Future<Either<Failure, List<ProductEntity>>> getProducts() async {
    try {
      final data =
          await databaseServices.getData(
                path: FirebaseEndpoints.getProducts,
                query: {},
              )
              as List<Map<String, dynamic>>;
      final List<ProductModel> products =
          data.map(ProductModel.fromJson).toList();
      final List<ProductEntity> productsEntity = products
          .map((e) => e.toEntity())
          .where((ProductEntity product) => product.isActive)
          .toList();
      return right(productsEntity);
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> addReviewToProduct(
    String productId,
    ReviewEntity review,
  ) async {
    try {
      // تحويل review إلى Map<String, dynamic>
      final reviewData = review.toMap();

      // إضافة المراجعة إلى المنتج في قاعدة البيانات
      await databaseServices.addReviewToProduct(productId, reviewData);

      // إرجاع null في حالة النجاح
      return right(null);
    } catch (e) {
      return left(ServerFailure('Error: $e'));
    }
  }

  @override
  Future<void> updateFavoriteStatus({
    required String productId,
    required bool isFavorite,
  }) async {
    await databaseServices.updateFavoriteStatus(
      productId: productId,
      isFavorite: isFavorite,
    );
  }

@override
Future<Either<Failure, List<WeeklyBasket>>> getWeeklyBaskets() async {
  try {
    final data = await databaseServices.getData(
      path: FirebaseEndpoints.baskets,
      query: {},
    );
    if (data is! List) return right(const []);
    final baskets = data
        .whereType<Map<dynamic, dynamic>>()
        .map(
          (e) => WeeklyBasket.fromJson(
            Map<String, dynamic>.from(e),
          ),
        )
        .where((basket) => basket.items.isNotEmpty)
        .toList();
    return right(baskets);
  } catch (e) {
    return left(ServerFailure(e.toString()));
  }
}

@override
Future<Either<Failure, List<ProductEntity>>> getWishlist() async {
  try {
    final rawData = await databaseServices.getData(
      path: 'products',
      query: {
        'isEqualTo': true,
        'field': 'isFavorite',
      },
    );

    // ✅ هنا بنحوّل الـ raw data إلى ProductEntity
    final products = (rawData as List).map((doc) => ProductEntity.fromMap(doc)).toList();

    return Right(products);
  } catch (e) {
    print('❌ Wishlist Error: $e');
    return Left(ServerFailure('فشل تحميل المفضلة'));
  }
}

}
