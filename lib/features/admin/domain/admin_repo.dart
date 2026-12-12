import 'package:dartz/dartz.dart';
import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/entities/promo_banner.dart';
import 'package:fakahani/core/networking/errors/failures.dart';
import 'package:fakahani/core/entities/review_entity.dart';
import 'package:fakahani/features/admin/domain/dashboard_stats.dart';
import 'package:fakahani/features/checkout/domain/entities/checkout_rewards.dart';
import 'package:fakahani/features/checkout/domain/entities/courier_info.dart';
import 'package:fakahani/features/checkout/domain/entities/delivery_zone.dart';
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

  // Stage 4: promo banners, delivery zones, gift fee.
  // Default bodies keep existing test fakes compiling; the
  // real implementation overrides every one.

  /// Every banner, including inactive/expired ones.
  Future<Either<Failure, List<PromoBanner>>> getBanners() async =>
      right(const <PromoBanner>[]);

  /// Creates or overwrites the banner document (id = banner id).
  Future<Either<Failure, void>> saveBanner(PromoBanner banner) async =>
      right(null);

  Future<Either<Failure, void>> deleteBanner(String id) async => right(null);

  /// Every delivery zone, including inactive ones.
  Future<Either<Failure, List<DeliveryZone>>> getZones() async =>
      right(const <DeliveryZone>[]);

  /// Creates or overwrites the zone document (id = zone id).
  Future<Either<Failure, void>> saveZone(DeliveryZone zone) async =>
      right(null);

  Future<Either<Failure, void>> deleteZone(String id) async => right(null);

  /// Admin-set gift-wrapping fee (`settings/store`), 0 = free.
  Future<Either<Failure, double>> getGiftWrappingFee() async => right(0);

  Future<Either<Failure, void>> saveGiftWrappingFee(double fee) async =>
      right(null);

  // Stage 5: strong dashboard. Default bodies keep existing
  // test fakes compiling; the real implementation overrides.

  /// Customers aggregated from real orders, enriched with
  /// user documents (admin read) when reachable.
  Future<Either<Failure, List<AdminCustomer>>> getCustomers(
    List<OrderPreviewEntity> orders,
  ) async => right(aggregateCustomers(orders: orders));

  /// Sets/clears the courier assignment on an order (live
  /// tracking fields). Also writes the customer's in-app
  /// notification entry for the courier update.
  Future<Either<Failure, void>> updateCourier({
    required String orderId,
    required CourierInfo courier,
  }) async => right(null);

  /// Moderates one embedded product review: approve
  /// (visible), hide, or delete it from the product.
  Future<Either<Failure, void>> moderateReview({
    required ProductEntity product,
    required ReviewEntity review,
    required ReviewModeration action,
  }) async => right(null);

  /// Admin-set minimum order (`settings/store.minOrderEgp`),
  /// 0 = no minimum. Remote Config `min_order_egp`, when set
  /// in the console, takes precedence in the app.
  Future<Either<Failure, double>> getMinOrderEgp() async => right(0);

  Future<Either<Failure, void>> saveMinOrderEgp(double value) async =>
      right(null);
}

/// Review moderation actions (Stage 5).
enum ReviewModeration { approve, hide, delete }
