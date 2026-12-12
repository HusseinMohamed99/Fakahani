import 'package:dartz/dartz.dart';
import 'package:fakahani/core/helpers/constants/firebase_endpoints.dart';
import 'package:fakahani/core/networking/errors/failures.dart';
import 'package:fakahani/core/networking/firebase/database_service.dart';
import 'package:fakahani/core/repos/orders_repo/orders_repo.dart';
import 'package:fakahani/features/checkout/data/model/order_model.dart';
import 'package:fakahani/features/checkout/data/model/order_preview_model.dart';
import 'package:fakahani/features/checkout/domain/entities/checkout_rewards.dart';
import 'package:fakahani/features/checkout/domain/entities/order_entity.dart';
import 'package:fakahani/features/checkout/domain/entities/order_preview_entity.dart';
import 'package:fakahani/features/checkout/domain/entities/order_status.dart';
import 'package:fakahani/features/loyalty/domain/loyalty_tier.dart';

class OrdersRepoImpl implements OrdersRepo {
  OrdersRepoImpl(this.databaseServices);

  final DatabaseServices databaseServices;

  static const String _ordersPath = FirebaseEndpoints.addOrders;

  @override
  Future<Either<Failure, void>> addOrder({
    required OrderEntity orderEntity,
  }) async {
    try {
      final model = OrderModel.fromEntity(orderEntity);
      // `userId` duplicates the historic `uId` field: the
      // published security rules authorize order documents by
      // `userId`, while older queries read `uId`. Both are
      // written so neither side breaks.
      final data = <String, dynamic>{
        ...model.toJson(),
        'userId': orderEntity.userID,
      };
      final db = databaseServices;
      if (db is TransactionalDatabaseServices) {
        // Order creation + loyalty earn/redeem in ONE
        // transaction: no double-spend, no lost points, and
        // the order never lands without its points (or the
        // points without the order). A redemption the balance
        // cannot cover fails the whole placement honestly.
        await (db as TransactionalDatabaseServices).createOrderWithLoyalty(
          orderId: model.orderId,
          orderData: data,
          userId: orderEntity.userID,
          pointsEarned: orderEntity.pointsEarned,
          pointsRedeemed: orderEntity.pointsRedeemed,
        );
      } else {
        // Test-fake fallback only; production always has the
        // transactional service. The document id is the order
        // id, so tracking can address the document directly.
        await databaseServices.addData(
          path: _ordersPath,
          data: data,
          documentID: model.orderId,
        );
        await _applyLoyaltyPoints(orderEntity);
      }
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Coupon?> getCoupon(String code, {String? userId}) async {
    final normalized = Coupon.normalizeCode(code);
    if (normalized.isEmpty) return null;
    try {
      // Personal coupon first: issued to this user, unused.
      if (userId != null && userId.isNotEmpty) {
        final personal = await databaseServices.getData(
          path: 'users/$userId/coupons',
          documentID: normalized,
        );
        if (personal is Map) {
          final parsed = PersonalCoupon.fromJson(
            Map<String, dynamic>.from(personal),
            documentId: normalized,
            fallbackOwnerId: userId,
          );
          if (!parsed.used &&
              (parsed.ownerId.isEmpty || parsed.ownerId == userId)) {
            return parsed.coupon;
          }
          return null;
        }
      }
      final byId = await databaseServices.getData(
        path: FirebaseEndpoints.coupons,
        documentID: normalized,
      );
      if (byId is Map) {
        final map = Map<String, dynamic>.from(byId);
        final owner = map['ownerId']?.toString() ?? '';
        if (owner.isNotEmpty && owner != userId) return null;
        if (map['used'] == true) return null;
        return Coupon.fromJson(map, documentId: normalized);
      }
      final byField = await databaseServices.getData(
        path: FirebaseEndpoints.coupons,
        query: {'field': 'code', 'isEqualTo': normalized},
      );
      if (byField is List && byField.isNotEmpty) {
        final first = byField.first;
        if (first is Map) {
          final map = Map<String, dynamic>.from(first);
          final owner = map['ownerId']?.toString() ?? '';
          if (owner.isNotEmpty && owner != userId) return null;
          if (map['used'] == true) return null;
          return Coupon.fromJson(map);
        }
      }
      return null;
    } catch (_) {
      // Missing collection / rules denial reads as "no such
      // coupon" at checkout instead of crashing it.
      return null;
    }
  }

  @override
  Future<int> getLoyaltyBalance(String userId) async {
    try {
      final data = await databaseServices.getData(
        path: FirebaseEndpoints.usersCollection,
        documentID: userId,
      );
      if (data is Map) {
        final points = (data['loyaltyPoints'] as num?)?.toInt();
        return points == null || points < 0 ? 0 : points;
      }
      return 0;
    } catch (_) {
      return 0;
    }
  }

  @override
  Future<LoyaltyProfile> getLoyaltyProfile(String userId) async {
    try {
      final data = await databaseServices.getData(
        path: FirebaseEndpoints.usersCollection,
        documentID: userId,
      );
      if (data is Map) {
        return LoyaltyProfile.fromUserData(Map<String, dynamic>.from(data));
      }
      return const LoyaltyProfile();
    } catch (_) {
      return const LoyaltyProfile();
    }
  }

  @override
  Future<List<PersonalCoupon>> getPersonalCoupons(String userId) async {
    try {
      final result = await databaseServices.getData(
        path: 'users/$userId/coupons',
      );
      if (result is! List) return const [];
      return result
          .whereType<Map<dynamic, dynamic>>()
          .map(
            (e) => PersonalCoupon.fromJson(
              Map<String, dynamic>.from(e),
              fallbackOwnerId: userId,
            ),
          )
          .where((c) => c.code.isNotEmpty)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<String> ensureReferralCode(String userId) async {
    final code = ReferralRules.codeForUser(userId);
    try {
      final existing = await databaseServices.getData(
        path: 'referralCodes',
        documentID: code,
      );
      if (existing is! Map) {
        await databaseServices.addData(
          path: 'referralCodes',
          documentID: code,
          data: {
            'userId': userId,
            'code': code,
            'createdAt': DateTime.now().toIso8601String(),
          },
        );
      }
    } catch (_) {
      // Code is deterministic; showing it never blocks on the
      // registry write (rules publish pending is reported).
    }
    return code;
  }

  @override
  Future<ReferralStatus> redeemReferral({
    required String userId,
    required String code,
  }) async {
    final normalized = ReferralRules.normalizeCode(code);
    if (!ReferralRules.isWellFormed(normalized)) {
      return ReferralStatus.invalidCode;
    }
    final db = databaseServices;
    if (db is! TransactionalDatabaseServices) {
      return ReferralStatus.failure;
    }
    try {
      final status = await (db as TransactionalDatabaseServices)
          .redeemReferralCode(
            userId: userId,
            code: normalized,
            rewardPoints: ReferralRules.rewardPoints,
          );
      return switch (status) {
        'success' => ReferralStatus.success,
        'selfReferral' => ReferralStatus.selfReferral,
        'alreadyRedeemed' => ReferralStatus.alreadyRedeemed,
        _ => ReferralStatus.notFound,
      };
    } catch (_) {
      return ReferralStatus.failure;
    }
  }

  @override
  Future<int> claimReferralCredits(String userId) async {
    final db = databaseServices;
    if (db is! TransactionalDatabaseServices) return 0;
    try {
      return await (db as TransactionalDatabaseServices).claimReferralCredits(
        userId,
      );
    } catch (_) {
      return 0;
    }
  }

  /// Legacy read-modify-write of `loyaltyPoints`, kept only
  /// for the non-transactional test-fake fallback above.
  /// Production goes through the Firestore transaction.
  Future<void> _applyLoyaltyPoints(OrderEntity order) async {
    final delta = order.pointsEarned - order.pointsRedeemed;
    if (delta == 0) return;
    try {
      final balance = await getLoyaltyBalance(order.userID);
      final next = balance + delta;
      await databaseServices.updateData(
        path: FirebaseEndpoints.usersCollection,
        documentID: order.userID,
        data: {'loyaltyPoints': next < 0 ? 0 : next},
      );
    } catch (_) {
      // Non-fatal: the order itself already succeeded.
    }
  }

  @override
  Future<Either<Failure, List<OrderPreviewEntity>>> getUserOrders(
    String userId,
  ) async {
    try {
      final result = await databaseServices.getData(
        path: _ordersPath,
        query: {'field': 'uId', 'isEqualTo': userId},
      );
      return Right(_parseOrders(result));
    } catch (e) {
      return Left(ServerFailure('فشل تحميل الطلبات: $e'));
    }
  }

  @override
  Stream<List<OrderPreviewEntity>> watchUserOrders(String userId) {
    return databaseServices
        .watchWhere(path: _ordersPath, field: 'uId', isEqualTo: userId)
        .map(_parseOrders);
  }

  @override
  Future<Either<Failure, OrderPreviewEntity>> trackOrder(String orderId) async {
    try {
      final order = await _findOrder(orderId);
      if (order == null) {
        return Left(ServerFailure('الطلب غير موجود'));
      }
      return Right(order);
    } catch (e) {
      return Left(ServerFailure('فشل تتبع الطلب'));
    }
  }

  @override
  Future<Either<Failure, void>> cancelOrder({
    required String orderId,
    required String userId,
  }) async {
    try {
      final guard = await _guardEditable(orderId, userId);
      if (guard != null) return Left(guard);
      final updated = await databaseServices.updateWhere(
        path: _ordersPath,
        field: 'orderId',
        isEqualTo: orderId,
        data: {
          'status': OrderStatus.cancelled.firestoreValue,
          'statusUpdatedAt': DateTime.now().toIso8601String(),
        },
      );
      if (!updated) return Left(ServerFailure('الطلب غير موجود'));
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure('فشل إلغاء الطلب: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> updateOrderDelivery({
    required String orderId,
    required String userId,
    String? deliverySlotId,
    String? addressNote,
  }) async {
    try {
      final guard = await _guardEditable(orderId, userId);
      if (guard != null) return Left(guard);
      final updated = await databaseServices.updateWhere(
        path: _ordersPath,
        field: 'orderId',
        isEqualTo: orderId,
        data: {
          if (deliverySlotId != null) 'deliverySlot': deliverySlotId,
          if (addressNote != null) 'addressNote': addressNote,
          'statusUpdatedAt': DateTime.now().toIso8601String(),
        },
      );
      if (!updated) return Left(ServerFailure('الطلب غير موجود'));
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure('فشل تعديل الطلب: $e'));
    }
  }

  List<OrderPreviewEntity> _parseOrders(dynamic result) {
    final orders = (result as List)
        .whereType<Map<dynamic, dynamic>>()
        .map((e) => OrderPreviewModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    orders.sort((a, b) => b.date.compareTo(a.date));
    return orders;
  }

  /// Finds an order by its `orderId` field (works for both the
  /// old auto-id documents and the new id-addressed ones),
  /// falling back to a direct document read.
  Future<OrderPreviewEntity?> _findOrder(String orderId) async {
    final result = await databaseServices.getData(
      path: _ordersPath,
      query: {'field': 'orderId', 'isEqualTo': orderId},
    );
    final orders = _parseOrders(result);
    if (orders.isNotEmpty) return orders.first;
    final data = await databaseServices.getData(
      path: _ordersPath,
      documentID: orderId,
    );
    if (data == null) return null;
    return OrderPreviewModel.fromJson(Map<String, dynamic>.from(data as Map));
  }

  /// Returns a failure when the order may not be cancelled or
  /// edited by [userId], or null when the write may proceed.
  /// The status is re-read from Firestore here so a stale UI
  /// cannot cancel an order that already entered preparation.
  Future<Failure?> _guardEditable(String orderId, String userId) async {
    final result = await databaseServices.getData(
      path: _ordersPath,
      query: {'field': 'orderId', 'isEqualTo': orderId},
    );
    final docs = (result as List).whereType<Map<dynamic, dynamic>>().toList();
    if (docs.isEmpty) return ServerFailure('الطلب غير موجود');
    final doc = Map<String, dynamic>.from(docs.first);
    if (doc['uId']?.toString() != userId) {
      return ServerFailure('الطلب غير موجود');
    }
    final status = OrderStatus.parse(doc['status']?.toString());
    if (!status.canCancel) {
      return ServerFailure('لا يمكن تعديل الطلب بعد بدء التجهيز');
    }
    return null;
  }
}
