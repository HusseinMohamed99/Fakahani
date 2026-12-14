import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fakahani/core/entities/review_entity.dart';
import 'package:fakahani/core/helpers/constants/firebase_keys.dart';
import 'package:fakahani/core/helpers/functions/app_logs.dart';
import 'package:fakahani/core/networking/firebase/database_service.dart';
import 'package:fakahani/features/checkout/domain/entities/checkout_rewards.dart';

class FirestoreServices
    implements DatabaseServices, TransactionalDatabaseServices {
  // Lazy: constructing the service (e.g. in DI or tests) must
  // not crash before Firebase.initializeApp has run; only an
  // actual call touches the instance.
  FirebaseFirestore get firestore => FirebaseFirestore.instance;

  @override
  Future<void> addData({
    required String path,
    required Map<String, dynamic> data,
    String? documentID,
  }) async {
    try {
      if (documentID != null) {
        await firestore.collection(path).doc(documentID).set(data);
      } else {
        await firestore.collection(path).add(data);
      }
    } catch (e) {
      rethrow; // يمكنك هنا إضافة سجلات الأخطاء أو إعادة الخطأ
    }
  }

  @override
  Future<dynamic> getData({
    required String path,
    String? documentID,
    Map<String, dynamic>? query,
  }) async {
    try {
      if (documentID != null) {
        final documentResponse = await firestore
            .collection(path)
            .doc(documentID)
            .get();
        return documentResponse.data();
      } else {
        Query<Map<String, dynamic>> documentResponse = firestore.collection(
          path,
        );

        if (query != null) {
          if (query.containsKey('searchField') &&
              query.containsKey('searchQuery')) {
            final field = query['searchField'];
            final value = query['searchQuery'];
            documentResponse = documentResponse
                .where(field, isGreaterThanOrEqualTo: value)
                .where(field, isLessThan: value + 'z');
          }

          if (query.containsKey('field') && query.containsKey('isEqualTo')) {
            final field = query['field'];
            final value = query['isEqualTo'];
            documentResponse = documentResponse.where(field, isEqualTo: value);
          }

          if (query.containsKey(FirebaseKeys.orderBy)) {
            final orderByField = query[FirebaseKeys.orderBy];
            final descending = query[FirebaseKeys.descending];
            documentResponse = documentResponse.orderBy(
              orderByField,
              descending: descending,
            );
          }

          if (query.containsKey(FirebaseKeys.limit)) {
            final limit = query[FirebaseKeys.limit];
            if (limit is int) {
              documentResponse = documentResponse.limit(limit);
            }
          }
        }

        final result = await documentResponse.get();
        return result.docs.map((e) => e.data()).toList();
      }
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<bool> checkIfDocumentExists({
    required String path,
    required String documentID,
  }) async {
    try {
      final documentResponse = await firestore
          .collection(path)
          .doc(documentID)
          .get();
      return documentResponse.exists;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> deleteData({
    required String path,
    required String documentID,
  }) async {
    try {
      await firestore.collection(path).doc(documentID).delete();
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> updateData({
    required String path,
    required Map<String, dynamic> data,
    required String documentID,
  }) async {
    try {
      // تحديث الـ reviews مع بيانات المنتج
      await firestore
          .collection(path)
          .doc(documentID)
          .set(data, SetOptions(merge: true));
    } catch (e) {
      AppLogs.errorLog('Error updating data: $e');
      rethrow;
    }
  }

  @override
  Stream<List<Map<String, dynamic>>> watchWhere({
    required String path,
    required String field,
    required Object isEqualTo,
  }) {
    return firestore
        .collection(path)
        .where(field, isEqualTo: isEqualTo)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  @override
  Future<bool> updateWhere({
    required String path,
    required String field,
    required Object isEqualTo,
    required Map<String, dynamic> data,
  }) async {
    final snapshot = await firestore
        .collection(path)
        .where(field, isEqualTo: isEqualTo)
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) return false;
    await snapshot.docs.first.reference.update(data);
    return true;
  }

  @override
  Future<void> addReviewToProduct(
    String productId,
    Map<String, dynamic> reviewData,
  ) async {
    try {
      final productRef = firestore.collection('products').doc(productId);
      final productDoc = await productRef.get();

      if (productDoc.exists) {
        final productData = productDoc.data();
        final reviews = List<Map<String, dynamic>>.from(
          productData?['reviews'] ?? [],
        );
        reviews.add(reviewData);

        await productRef.update({'reviews': reviews});
      } else {
        throw Exception('Product not found!');
      }
    } catch (e) {
      rethrow; // إعادة الخطأ لتتم معالجته في مكان آخر
    }
  }

  @override
  Future<void> createOrderWithLoyalty({
    required String orderId,
    required Map<String, dynamic> orderData,
    required String userId,
    required int pointsEarned,
    required int pointsRedeemed,
  }) async {
    final orderRef = firestore.collection('orders').doc(orderId);
    final userRef = firestore.collection('users').doc(userId);
    await firestore.runTransaction((transaction) async {
      final orderSnapshot = await transaction.get(orderRef);
      if (orderSnapshot.exists) {
        throw StateError('order-already-exists');
      }
      final userSnapshot = await transaction.get(userRef);
      final rawBalance = userSnapshot.data()?['loyaltyPoints'];
      final balance = rawBalance is num && rawBalance > 0
          ? rawBalance.toInt()
          : 0;
      final next = LoyaltyRules.balanceAfter(
        balance: balance,
        earned: pointsEarned,
        redeemed: pointsRedeemed,
      );
      if (next == null) {
        throw StateError('insufficient-loyalty-points');
      }
      transaction.set(orderRef, orderData);
      if (pointsEarned != 0 || pointsRedeemed != 0) {
        // Lifetime earned drives loyalty tiers and only grows;
        // redeeming never demotes a tier.
        final rawLifetime = userSnapshot.data()?['lifetimePointsEarned'];
        final lifetime = rawLifetime is num && rawLifetime > 0
            ? rawLifetime.toInt()
            : 0;
        transaction.set(userRef, {
          'loyaltyPoints': next,
          'lifetimePointsEarned': lifetime + pointsEarned,
        }, SetOptions(merge: true));
      }
    });
  }

  @override
  Future<String> redeemReferralCode({
    required String userId,
    required String code,
    required int rewardPoints,
  }) async {
    final codeRef = firestore.collection('referralCodes').doc(code);
    final userRef = firestore.collection('users').doc(userId);
    return firestore.runTransaction((transaction) async {
      final codeSnapshot = await transaction.get(codeRef);
      final referrerId = codeSnapshot.data()?['userId']?.toString();
      if (!codeSnapshot.exists || referrerId == null || referrerId.isEmpty) {
        return 'notFound';
      }
      if (referrerId == userId) return 'selfReferral';
      final userSnapshot = await transaction.get(userRef);
      final data = userSnapshot.data() ?? const <String, dynamic>{};
      if ((data['referredBy']?.toString() ?? '').isNotEmpty) {
        return 'alreadyRedeemed';
      }
      int read(String key) {
        final value = (data[key] as num?)?.toInt() ?? 0;
        return value < 0 ? 0 : value;
      }

      transaction.set(userRef, {
        'loyaltyPoints': read('loyaltyPoints') + rewardPoints,
        'lifetimePointsEarned': read('lifetimePointsEarned') + rewardPoints,
        'referredBy': code,
        'referredByUserId': referrerId,
      }, SetOptions(merge: true));
      // Referrer reward as a claimable credit under their own
      // tree; the document id is the redeemer, so it can be
      // created exactly once per friend.
      final creditRef = firestore
          .collection('users')
          .doc(referrerId)
          .collection('referralCredits')
          .doc(userId);
      transaction.set(creditRef, {
        'points': rewardPoints,
        'claimed': false,
        'fromUserId': userId,
        'code': code,
        'createdAt': DateTime.now().toIso8601String(),
      });
      return 'success';
    });
  }

  @override
  Future<int> claimReferralCredits(String userId) async {
    final creditsRef = firestore
        .collection('users')
        .doc(userId)
        .collection('referralCredits');
    final snapshot = await creditsRef
        .where('claimed', isEqualTo: false)
        .limit(50)
        .get();
    if (snapshot.docs.isEmpty) return 0;
    final userRef = firestore.collection('users').doc(userId);
    return firestore.runTransaction((transaction) async {
      final userSnapshot = await transaction.get(userRef);
      final data = userSnapshot.data() ?? const <String, dynamic>{};
      int read(String key) {
        final value = (data[key] as num?)?.toInt() ?? 0;
        return value < 0 ? 0 : value;
      }

      var total = 0;
      for (final doc in snapshot.docs) {
        final fresh = await transaction.get(doc.reference);
        if (fresh.data()?['claimed'] == true) continue;
        final points = (fresh.data()?['points'] as num?)?.toInt() ?? 0;
        if (points <= 0) continue;
        total += points;
        transaction.update(doc.reference, {'claimed': true});
      }
      if (total > 0) {
        transaction.set(userRef, {
          'loyaltyPoints': read('loyaltyPoints') + total,
          'lifetimePointsEarned': read('lifetimePointsEarned') + total,
        }, SetOptions(merge: true));
      }
      return total;
    });
  }

  @override
  Future<void> deleteUserDocumentTree(String userId) async {
    final userRef = firestore.collection('users').doc(userId);
    // Firestore never cascades: every subcollection document
    // must be deleted explicitly, in bounded batches, while
    // the owner is still signed in.
    for (final subcollection in const [
      'favorites',
      'addresses',
      'notifications',
      'coupons',
      'referralCredits',
      'stock_alerts',
    ]) {
      while (true) {
        final snapshot = await userRef
            .collection(subcollection)
            .limit(200)
            .get();
        if (snapshot.docs.isEmpty) break;
        final batch = firestore.batch();
        for (final doc in snapshot.docs) {
          batch.delete(doc.reference);
        }
        await batch.commit();
        if (snapshot.docs.length < 200) break;
      }
    }
    await userRef.delete();
    // The cart lives in its own top-level document; removing
    // it is best-effort so a rules denial there can never
    // block deleting the account itself.
    try {
      await firestore.collection('cart').doc(userId).delete();
    } catch (_) {
      // Orphaned cart doc holds no account credentials.
    }
  }
}
