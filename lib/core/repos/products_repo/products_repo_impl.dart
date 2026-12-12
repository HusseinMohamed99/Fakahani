import 'package:fakahani/core/entities/catalog_category.dart';
import 'package:fakahani/core/entities/promo_banner.dart';
import 'package:dartz/dartz.dart';
import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/entities/review_entity.dart';
import 'package:fakahani/core/helpers/constants/firebase_endpoints.dart';
import 'package:fakahani/core/helpers/constants/firebase_keys.dart';
import 'package:fakahani/core/helpers/functions/get_user.dart';
import 'package:fakahani/core/models/product_model.dart';
import 'package:fakahani/core/networking/errors/failures.dart';
import 'package:fakahani/core/networking/firebase/database_service.dart';
import 'package:fakahani/core/repos/products_repo/products_repo.dart';
import 'package:fakahani/features/home/domain/entities/weekly_basket.dart';
import 'package:fakahani/features/storefront/data/storefront_store.dart';

class ProductsRepoImpl extends ProductsRepo {
  ProductsRepoImpl(this.databaseServices, {String? Function()? userIdProvider})
    : _userIdProvider = userIdProvider ?? tryGetUserId;

  final DatabaseServices databaseServices;
  final String? Function() _userIdProvider;

  @override
  Future<Either<Failure, List<CatalogCategory>>> getCategories() async {
    try {
      final docs = await databaseServices.getData(
        path: FirebaseEndpoints.categories,
        query: {},
      );
      return right(CatalogCategory.parse(docs as List));
    } catch (error) {
      return left(ServerFailure(error.toString()));
    }
  }

  /// Favorites are per-user documents under
  /// `users/{uid}/favorites/{productId}`. The historic global
  /// `isFavorite` flag on the product document is neither read
  /// nor written any more: one customer's heart must never
  /// show on another customer's phone.
  String _favoritesPath(String userId) =>
      '${FirebaseEndpoints.usersCollection}/$userId/favorites';

  /// The signed-in user's favorite product ids; empty when
  /// signed out or unreadable (catalogue still loads).
  Future<Set<String>> _favoriteIds() async {
    final userId = _userIdProvider();
    if (userId == null || userId.isEmpty) return const {};
    try {
      final data = await databaseServices.getData(
        path: _favoritesPath(userId),
        query: {},
      );
      if (data is! List) return const {};
      return data
          .whereType<Map<dynamic, dynamic>>()
          .map((doc) => doc['productId']?.toString() ?? '')
          .where((id) => id.isNotEmpty)
          .toSet();
    } catch (_) {
      return const {};
    }
  }

  Future<List<ProductEntity>> _withFavorites(
    List<ProductEntity> products,
  ) async {
    final favoriteIds = await _favoriteIds();
    return products
        .map(
          (product) =>
              product.copyWith(isFavorite: favoriteIds.contains(product.id)),
        )
        .toList();
  }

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
      return right(await _withFavorites(products));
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
      final List<ProductModel> products = data
          .map(ProductModel.fromJson)
          .toList();
      final List<ProductEntity> productsEntity = products
          .map((e) => e.toEntity())
          .where((ProductEntity product) => product.isActive)
          .toList();
      return right(await _withFavorites(productsEntity));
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
      final reviewData = review.toMap();
      await databaseServices.addReviewToProduct(productId, reviewData);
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
    final userId = _userIdProvider();
    if (userId == null || userId.isEmpty) {
      // Signed out: favorites need an account. Throwing lets
      // the cubit revert the heart instead of pretending the
      // favorite was saved.
      throw StateError('favorites-require-sign-in');
    }
    if (isFavorite) {
      await databaseServices.addData(
        path: _favoritesPath(userId),
        documentID: productId,
        data: {
          'productId': productId,
          'createdAt': DateTime.now().toIso8601String(),
        },
      );
    } else {
      await databaseServices.deleteData(
        path: _favoritesPath(userId),
        documentID: productId,
      );
    }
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
          .map((e) => WeeklyBasket.fromJson(Map<String, dynamic>.from(e)))
          .where((basket) => basket.items.isNotEmpty)
          .toList();
      return right(baskets);
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<PromoBanner>>> getBanners() async {
    // StorefrontStore already returns the honest empty
    // fallback on any read failure.
    return right(await StorefrontStore(databaseServices).loadBanners());
  }

  @override
  Future<Either<Failure, List<ProductEntity>>> getWishlist() async {
    final userId = _userIdProvider();
    if (userId == null || userId.isEmpty) {
      // Graceful signed-out wishlist: an honest empty list,
      // never another user's favorites and never a crash.
      return right(const []);
    }
    try {
      final favoriteIds = await _favoriteIds();
      if (favoriteIds.isEmpty) return right(const []);
      final result = await getProducts();
      return result.map(
        (products) => products
            .where((product) => favoriteIds.contains(product.id))
            .map((product) => product.copyWith(isFavorite: true))
            .toList(),
      );
    } catch (e) {
      return Left(ServerFailure('فشل تحميل المفضلة'));
    }
  }
}
