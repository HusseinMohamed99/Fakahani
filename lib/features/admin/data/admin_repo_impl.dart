import 'package:dartz/dartz.dart';
import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/entities/review_entity.dart';
import 'package:fakahani/features/admin/domain/dashboard_stats.dart';
import 'package:fakahani/features/checkout/domain/entities/courier_info.dart';
import 'package:fakahani/core/entities/promo_banner.dart';
import 'package:fakahani/core/helpers/constants/firebase_endpoints.dart';
import 'package:fakahani/core/models/product_model.dart';
import 'package:fakahani/core/networking/errors/failures.dart';
import 'package:fakahani/core/networking/firebase/database_service.dart';
import 'package:fakahani/features/admin/domain/admin_gate.dart';
import 'package:fakahani/features/admin/domain/admin_repo.dart';
import 'package:fakahani/features/admin/domain/seed_categories.dart';
import 'package:fakahani/features/checkout/data/model/order_preview_model.dart';
import 'package:fakahani/features/checkout/domain/entities/checkout_rewards.dart';
import 'package:fakahani/features/checkout/domain/entities/delivery_zone.dart';
import 'package:fakahani/features/checkout/domain/entities/order_preview_entity.dart';
import 'package:fakahani/features/checkout/domain/entities/order_status.dart';
import 'package:fakahani/features/home/domain/entities/weekly_basket.dart';
import 'package:fakahani/features/storefront/data/storefront_store.dart';

class AdminRepoImpl implements AdminRepo {
  AdminRepoImpl(this.databaseServices);

  final DatabaseServices databaseServices;

  @override
  Future<bool> checkIsAdmin({
    required String userId,
    String? email,
    bool cachedIsAdmin = false,
  }) async {
    if (userId.trim().isEmpty) return false;
    try {
      final dynamic data = await databaseServices.getData(
        path: FirebaseEndpoints.usersCollection,
        documentID: userId,
      );
      final bool? documentFlag = data is Map ? data['isAdmin'] == true : null;
      return isAdminUser(
        documentIsAdmin: documentFlag,
        documentReadable: data is Map,
        cachedIsAdmin: cachedIsAdmin,
        uid: userId,
        email: email,
      );
    } catch (_) {
      // Offline / rules denial: fall back to allowlist +
      // the flag cached at sign-in (see admin_gate.dart).
      return isAdminUser(
        documentReadable: false,
        cachedIsAdmin: cachedIsAdmin,
        uid: userId,
        email: email,
      );
    }
  }

  @override
  Future<Either<Failure, List<ProductEntity>>> getProducts() async {
    try {
      final dynamic data = await databaseServices.getData(
        path: FirebaseEndpoints.getProducts,
        query: <String, dynamic>{},
      );
      if (data is! List) return right(const <ProductEntity>[]);
      final List<ProductEntity> products =
          data
              .whereType<Map<dynamic, dynamic>>()
              .map(
                (Map<dynamic, dynamic> e) => ProductModel.fromJson(
                  Map<String, dynamic>.from(e),
                ).toEntity(),
              )
              .toList()
            ..sort(
              (ProductEntity a, ProductEntity b) => a.name.compareTo(b.name),
            );
      return right(products);
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> saveProduct(
    ProductEntity product, {
    required bool isNew,
  }) async {
    try {
      final Map<String, dynamic> data = product.toMap();
      if (isNew) {
        // Document id = code, matching how reviews/favorites
        // already address product documents by id.
        await databaseServices.addData(
          path: FirebaseEndpoints.getProducts,
          data: data,
          documentID: product.code,
        );
        return right(null);
      }
      // Never clobber customer-generated fields on edit.
      data
        ..remove('reviews')
        ..remove('avgRating')
        ..remove('ratingCount')
        ..remove('sellingCount')
        ..remove('isFavorite');
      try {
        await databaseServices.updateData(
          path: FirebaseEndpoints.getProducts,
          data: data,
          documentID: product.id.isEmpty ? product.code : product.id,
        );
      } catch (_) {
        final bool updated = await databaseServices.updateWhere(
          path: FirebaseEndpoints.getProducts,
          field: 'code',
          isEqualTo: product.code,
          data: data,
        );
        if (!updated) {
          return left(ServerFailure('Product not found: ${product.code}'));
        }
      }
      return right(null);
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteProduct(ProductEntity product) async {
    try {
      await databaseServices.deleteData(
        path: FirebaseEndpoints.getProducts,
        documentID: product.id.isEmpty ? product.code : product.id,
      );
      return right(null);
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<OrderPreviewEntity>>> getAllOrders() async {
    try {
      final dynamic data = await databaseServices.getData(
        path: FirebaseEndpoints.addOrders,
        query: <String, dynamic>{},
      );
      if (data is! List) return right(const <OrderPreviewEntity>[]);
      final List<OrderPreviewEntity> orders =
          data
              .whereType<Map<dynamic, dynamic>>()
              .map(
                (Map<dynamic, dynamic> e) =>
                    OrderPreviewModel.fromJson(Map<String, dynamic>.from(e)),
              )
              .toList()
            ..sort(
              (OrderPreviewEntity a, OrderPreviewEntity b) =>
                  b.date.compareTo(a.date),
            );
      return right(orders);
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateOrderStatus({
    required String orderId,
    required OrderStatus next,
  }) async {
    try {
      // Re-read the stored status so a stale admin list can
      // never force an illegal transition.
      final dynamic result = await databaseServices.getData(
        path: FirebaseEndpoints.addOrders,
        query: <String, dynamic>{'field': 'orderId', 'isEqualTo': orderId},
      );
      final List<Map<dynamic, dynamic>> docs = result is List
          ? result.whereType<Map<dynamic, dynamic>>().toList()
          : const <Map<dynamic, dynamic>>[];
      if (docs.isEmpty) {
        return left(ServerFailure('Order not found: $orderId'));
      }
      final OrderStatus current = OrderStatus.parse(
        docs.first['status']?.toString(),
      );
      if (!current.canTransitionTo(next)) {
        return left(
          ServerFailure(
            'Illegal order transition: ${current.name} -> ${next.name}',
          ),
        );
      }
      final bool updated = await databaseServices.updateWhere(
        path: FirebaseEndpoints.addOrders,
        field: 'orderId',
        isEqualTo: orderId,
        data: <String, dynamic>{
          'status': next.firestoreValue,
          'statusUpdatedAt': DateTime.now().toIso8601String(),
        },
      );
      if (!updated) {
        return left(ServerFailure('Order not found: $orderId'));
      }
      // Stage 5: write the customer's in-app notification
      // entry right away (users/{uid}/notifications, admin
      // write allowed by rules). True server push still needs
      // a trusted sender (Cloud Function / server with FCM
      // credentials) — the stored fcmToken is ready for it,
      // but this app never fakes a push it cannot send.
      final ownerId =
          docs.first['userId']?.toString() ??
          docs.first['uId']?.toString() ??
          '';
      await _writeCustomerNotification(
        userId: ownerId,
        id: 'order_${orderId}_${next.name}',
        data: <String, dynamic>{
          'orderId': orderId,
          'status': next.firestoreValue,
          'type': 'order_status',
          'createdAt': DateTime.now().toIso8601String(),
        },
      );
      return right(null);
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Coupon>>> getCoupons() async {
    try {
      final dynamic data = await databaseServices.getData(
        path: FirebaseEndpoints.coupons,
        query: <String, dynamic>{},
      );
      if (data is! List) return right(const <Coupon>[]);
      final List<Coupon> coupons =
          data
              .whereType<Map<dynamic, dynamic>>()
              .map(
                (Map<dynamic, dynamic> e) =>
                    Coupon.fromJson(Map<String, dynamic>.from(e)),
              )
              .where((Coupon coupon) => coupon.code.isNotEmpty)
              .toList()
            ..sort((Coupon a, Coupon b) => a.code.compareTo(b.code));
      return right(coupons);
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> saveCoupon(Coupon coupon) async {
    try {
      final String code = Coupon.normalizeCode(coupon.code);
      await databaseServices.addData(
        path: FirebaseEndpoints.coupons,
        documentID: code,
        data: <String, dynamic>{
          'code': code,
          if (coupon.percentOff != null) 'percentOff': coupon.percentOff,
          if (coupon.fixedOff != null) 'fixedOff': coupon.fixedOff,
          'minSubtotal': coupon.minSubtotal,
          if (coupon.maxDiscount != null) 'maxDiscount': coupon.maxDiscount,
          if (coupon.expiresAt != null)
            'expiresAt': coupon.expiresAt!.toIso8601String(),
          'active': coupon.active,
        },
      );
      return right(null);
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteCoupon(String code) async {
    try {
      await databaseServices.deleteData(
        path: FirebaseEndpoints.coupons,
        documentID: Coupon.normalizeCode(code),
      );
      return right(null);
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<WeeklyBasket>>> getBaskets() async {
    try {
      final dynamic data = await databaseServices.getData(
        path: FirebaseEndpoints.baskets,
        query: <String, dynamic>{},
      );
      if (data is! List) return right(const <WeeklyBasket>[]);
      final List<WeeklyBasket> baskets = data
          .whereType<Map<dynamic, dynamic>>()
          .map(
            (Map<dynamic, dynamic> e) =>
                WeeklyBasket.fromJson(Map<String, dynamic>.from(e)),
          )
          .toList();
      return right(baskets);
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> saveBasket(WeeklyBasket basket) async {
    try {
      await databaseServices.addData(
        path: FirebaseEndpoints.baskets,
        documentID: basket.id,
        data: <String, dynamic>{
          'id': basket.id,
          if (basket.nameAr != null) 'nameAr': basket.nameAr,
          if (basket.nameEn != null) 'nameEn': basket.nameEn,
          if (basket.name != null) 'name': basket.name,
          if (basket.price != null) 'price': basket.price,
          'items': basket.items
              .map(
                (BasketItemSpec item) => <String, dynamic>{
                  'productCode': item.productCode,
                  'quantity': item.quantity,
                },
              )
              .toList(),
        },
      );
      return right(null);
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, int>> seedCategories() async {
    try {
      final dynamic data = await databaseServices.getData(
        path: FirebaseEndpoints.categories,
        query: <String, dynamic>{},
      );
      final Set<String> existingIds = data is List
          ? data
                .whereType<Map<dynamic, dynamic>>()
                .map((doc) => doc['id']?.toString() ?? '')
                .where((id) => id.isNotEmpty)
                .toSet()
          : <String>{};
      final missing = missingSeedCategories(existingIds);
      for (final category in missing) {
        await databaseServices.addData(
          path: FirebaseEndpoints.categories,
          documentID: category.id,
          data: category.toJson(),
        );
      }
      return right(missing.length);
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteBasket(String id) async {
    try {
      await databaseServices.deleteData(
        path: FirebaseEndpoints.baskets,
        documentID: id,
      );
      return right(null);
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<PromoBanner>>> getBanners() async {
    try {
      // No isActive filter: admin rules allow reading every
      // banner, including inactive ones to re-activate.
      final dynamic data = await databaseServices.getData(
        path: FirebaseEndpoints.banners,
        query: <String, dynamic>{},
      );
      if (data is! List) return right(const <PromoBanner>[]);
      return right(
        sortedBanners(
          data
              .whereType<Map<dynamic, dynamic>>()
              .map(
                (doc) => PromoBanner.fromJson(Map<String, dynamic>.from(doc)),
              )
              .where((banner) => banner.id.isNotEmpty)
              .toList(),
        ),
      );
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> saveBanner(PromoBanner banner) async {
    try {
      await databaseServices.addData(
        path: FirebaseEndpoints.banners,
        documentID: banner.id,
        data: banner.toJson(),
      );
      return right(null);
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteBanner(String id) async {
    try {
      await databaseServices.deleteData(
        path: FirebaseEndpoints.banners,
        documentID: id,
      );
      return right(null);
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<DeliveryZone>>> getZones() async {
    try {
      final dynamic data = await databaseServices.getData(
        path: FirebaseEndpoints.deliveryZones,
        query: <String, dynamic>{},
      );
      if (data is! List) return right(const <DeliveryZone>[]);
      return right(
        sortedZones(
          data
              .whereType<Map<dynamic, dynamic>>()
              .map(
                (doc) => DeliveryZone.fromJson(Map<String, dynamic>.from(doc)),
              )
              .where((zone) => zone.id.isNotEmpty)
              .toList(),
        ),
      );
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> saveZone(DeliveryZone zone) async {
    try {
      await databaseServices.addData(
        path: FirebaseEndpoints.deliveryZones,
        documentID: zone.id,
        data: zone.toJson(),
      );
      return right(null);
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteZone(String id) async {
    try {
      await databaseServices.deleteData(
        path: FirebaseEndpoints.deliveryZones,
        documentID: id,
      );
      return right(null);
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, double>> getGiftWrappingFee() async {
    try {
      final dynamic data = await databaseServices.getData(
        path: FirebaseEndpoints.settings,
        documentID: 'store',
      );
      return right(parseGiftWrappingFee(data));
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> saveGiftWrappingFee(double fee) async {
    final double value = fee < 0 ? 0 : fee;
    try {
      // Update first so other settings/store fields survive;
      // create the document when it does not exist yet.
      try {
        await databaseServices.updateData(
          path: FirebaseEndpoints.settings,
          documentID: 'store',
          data: <String, dynamic>{
            'giftWrappingFee': value,
            'updatedAt': DateTime.now().toIso8601String(),
          },
        );
      } catch (_) {
        await databaseServices.addData(
          path: FirebaseEndpoints.settings,
          documentID: 'store',
          data: <String, dynamic>{
            'giftWrappingFee': value,
            'updatedAt': DateTime.now().toIso8601String(),
          },
        );
      }
      return right(null);
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }

  /// Best-effort in-app notification write for one customer.
  /// The derived notifications center works even if this
  /// fails (offline/rules), so a failure never rolls back
  /// the admin action that triggered it.
  Future<void> _writeCustomerNotification({
    required String userId,
    required String id,
    required Map<String, dynamic> data,
  }) async {
    if (userId.trim().isEmpty) return;
    try {
      await databaseServices.addData(
        path: '${FirebaseEndpoints.usersCollection}/$userId/notifications',
        documentID: id,
        data: data,
      );
    } catch (_) {
      // See doc comment: derived center is the fallback.
    }
  }

  Future<Map<dynamic, dynamic>?> _findOrderDoc(String orderId) async {
    final dynamic result = await databaseServices.getData(
      path: FirebaseEndpoints.addOrders,
      query: <String, dynamic>{'field': 'orderId', 'isEqualTo': orderId},
    );
    if (result is! List) return null;
    final docs = result.whereType<Map<dynamic, dynamic>>().toList();
    return docs.isEmpty ? null : docs.first;
  }

  @override
  Future<Either<Failure, List<AdminCustomer>>> getCustomers(
    List<OrderPreviewEntity> orders,
  ) async {
    // Enrich from user documents when admin can read them;
    // orders alone still produce an honest customer list.
    var usersById = const <String, Map<String, dynamic>>{};
    try {
      final dynamic data = await databaseServices.getData(
        path: FirebaseEndpoints.usersCollection,
        query: <String, dynamic>{},
      );
      if (data is List) {
        usersById = <String, Map<String, dynamic>>{
          for (final doc in data.whereType<Map<dynamic, dynamic>>())
            if ((doc['uId']?.toString() ?? '').isNotEmpty)
              doc['uId'].toString(): Map<String, dynamic>.from(doc),
        };
      }
    } catch (_) {
      usersById = const <String, Map<String, dynamic>>{};
    }
    return right(aggregateCustomers(orders: orders, usersById: usersById));
  }

  @override
  Future<Either<Failure, void>> updateCourier({
    required String orderId,
    required CourierInfo courier,
  }) async {
    try {
      final doc = await _findOrderDoc(orderId);
      if (doc == null) {
        return left(ServerFailure('Order not found: $orderId'));
      }
      final bool updated = await databaseServices.updateWhere(
        path: FirebaseEndpoints.addOrders,
        field: 'orderId',
        isEqualTo: orderId,
        data: courier.toJson(),
      );
      if (!updated) {
        return left(ServerFailure('Order not found: $orderId'));
      }
      final ownerId = doc['userId']?.toString() ?? doc['uId']?.toString() ?? '';
      await _writeCustomerNotification(
        userId: ownerId,
        id: 'order_${orderId}_courier_${courier.status.name}',
        data: <String, dynamic>{
          'orderId': orderId,
          'status': doc['status']?.toString() ?? '',
          'type': 'courier_update',
          'courierStatus': courier.status.firestoreValue,
          if (courier.etaAt != null)
            'courierEtaAt': courier.etaAt!.toIso8601String(),
          'createdAt': DateTime.now().toIso8601String(),
        },
      );
      return right(null);
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> moderateReview({
    required ProductEntity product,
    required ReviewEntity review,
    required ReviewModeration action,
  }) async {
    try {
      // Reviews live embedded on the product document; write
      // the moderated list back (admin write by rules).
      final List<Map<String, dynamic>> reviews = <Map<String, dynamic>>[
        for (final existing in product.reviews)
          if (existing.id == review.id)
            if (action != ReviewModeration.delete)
              <String, dynamic>{
                ...existing.toMap(),
                'isHidden': action == ReviewModeration.hide,
                'isApproved': action == ReviewModeration.approve,
              }
            else
              ...const <Map<String, dynamic>>[]
          else
            existing.toMap(),
      ];
      final visible = reviews
          .where((r) => r['isHidden'] != true && r['isApproved'] != false)
          .toList();
      final double avg = visible.isEmpty
          ? 0
          : visible.fold<double>(
                  0,
                  (sum, r) => sum + ((r['ratting'] as num?) ?? 0),
                ) /
                visible.length;
      final data = <String, dynamic>{
        'reviews': reviews,
        'avgRating': avg,
        'ratingCount': visible.length,
      };
      try {
        await databaseServices.updateData(
          path: FirebaseEndpoints.getProducts,
          data: data,
          documentID: product.id.isEmpty ? product.code : product.id,
        );
      } catch (_) {
        final bool updated = await databaseServices.updateWhere(
          path: FirebaseEndpoints.getProducts,
          field: 'code',
          isEqualTo: product.code,
          data: data,
        );
        if (!updated) {
          return left(ServerFailure('Product not found: ${product.code}'));
        }
      }
      return right(null);
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, double>> getMinOrderEgp() async {
    try {
      final dynamic data = await databaseServices.getData(
        path: FirebaseEndpoints.settings,
        documentID: 'store',
      );
      return right(parseMinOrderEgp(data));
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> saveMinOrderEgp(double value) async {
    final double clamped = value < 0 ? 0 : value;
    try {
      try {
        await databaseServices.updateData(
          path: FirebaseEndpoints.settings,
          documentID: 'store',
          data: <String, dynamic>{
            'minOrderEgp': clamped,
            'updatedAt': DateTime.now().toIso8601String(),
          },
        );
      } catch (_) {
        await databaseServices.addData(
          path: FirebaseEndpoints.settings,
          documentID: 'store',
          data: <String, dynamic>{
            'minOrderEgp': clamped,
            'updatedAt': DateTime.now().toIso8601String(),
          },
        );
      }
      return right(null);
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }
}
