import 'package:dartz/dartz.dart';
import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/networking/errors/failures.dart';
import 'package:fakahani/features/checkout/domain/entities/checkout_rewards.dart';
import 'package:fakahani/features/checkout/domain/entities/order_preview_entity.dart';
import 'package:fakahani/features/checkout/domain/entities/order_status.dart';
import 'package:fakahani/features/home/domain/entities/weekly_basket.dart';

/// Simple admin data access (Phase 4 PR4) over the existing
/// Firestore collections: `products`, `orders`, `coupons`,
/// `baskets`, and the `isAdmin` flag on `users`. Kept as its
/// own repository so the customer-facing repo interfaces
/// (and their test fakes) stay untouched.
abstract class AdminRepo {
  /// Re-checks admin access against the user document
  /// (`isAdmin`), with the allowlist and the cached flag as
  /// documented in admin_gate.dart.
  Future<bool> checkIsAdmin({
    required String userId,
    String? email,
    bool cachedIsAdmin = false,
  });

  /// Every product, including inactive ones (the storefront
  /// hides those; admin must see them to re-activate).
  Future<Either<Failure, List<ProductEntity>>> getProducts();

  /// Creates ([isNew], document id = product code) or edits
  /// a product. Edits address the document by id and fall
  /// back to the `code` field for legacy documents.
  Future<Either<Failure, void>> saveProduct(
    ProductEntity product, {
    required bool isNew,
  });

  Future<Either<Failure, void>> deleteProduct(ProductEntity product);

  /// All orders, newest first.
  Future<Either<Failure, List<OrderPreviewEntity>>> getAllOrders();

  /// Moves an order to [next] only when the stored status
  /// legally transitions there (OrderStatus.canTransitionTo,
  /// re-read from Firestore). This status write is what the
  /// customer's tracking/notifications center reacts to.
  Future<Either<Failure, void>> updateOrderStatus({
    required String orderId,
    required OrderStatus next,
  });

  Future<Either<Failure, List<Coupon>>> getCoupons();

  /// Creates or overwrites the coupon document (id = code).
  Future<Either<Failure, void>> saveCoupon(Coupon coupon);

  Future<Either<Failure, void>> deleteCoupon(String code);

  /// Every stored weekly basket, including empty ones.
  Future<Either<Failure, List<WeeklyBasket>>> getBaskets();

  /// Creates or overwrites the basket document (id = basket id).
  Future<Either<Failure, void>> saveBasket(WeeklyBasket basket);

  Future<Either<Failure, void>> deleteBasket(String id);

  /// Seeds the starter categories (names ar/en only) into
  /// the `categories` collection. Idempotent: existing
  /// category ids are skipped, unknown ones untouched.
  /// Returns how many were newly added.
  Future<Either<Failure, int>> seedCategories();
}
