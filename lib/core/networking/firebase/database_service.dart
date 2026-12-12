abstract class DatabaseServices {
  Future<void> addData({
    required String path,
    required Map<String, dynamic> data,
    String? documentID,
  });

  Future<dynamic> getData({
    required String path,
    String? documentID,
    Map<String, dynamic>? query,
  });

  Future<bool> checkIfDocumentExists({
    required String path,
    required String documentID,
  });

  Future<void> deleteData({required String path, required String documentID});

  Future<void> updateData({
    required String path,
    required Map<String, dynamic> data,
    required String documentID,
  });

  /// Live documents of [path] where [field] equals [isEqualTo].
  /// Used for order tracking / notifications so status changes
  /// appear without a manual refresh.
  Stream<List<Map<String, dynamic>>> watchWhere({
    required String path,
    required String field,
    required Object isEqualTo,
  });

  /// Updates the first document of [path] where [field] equals
  /// [isEqualTo]. Orders placed before Phase 4 were added with
  /// an auto-generated document id, so they can only be found
  /// through their `orderId` field. Returns whether a document
  /// was found and updated.
  Future<bool> updateWhere({
    required String path,
    required String field,
    required Object isEqualTo,
    required Map<String, dynamic> data,
  });

  Future<void> addReviewToProduct(
    String productId,
    Map<String, dynamic> reviewData,
  );
}

/// Atomic multi-document operations the generic CRUD surface
/// cannot express. Implemented by the Firestore service;
/// repositories check for it and fall back to the plain CRUD
/// path only where a test fake does not provide it.
abstract interface class TransactionalDatabaseServices {
  /// Creates the order document and applies the loyalty
  /// earn/redeem to `users/{userId}.loyaltyPoints` in ONE
  /// Firestore transaction: either both land or neither does,
  /// so points can never be double-spent or lost on a partial
  /// failure. Throws [StateError] when the order already
  /// exists or the balance cannot cover [pointsRedeemed].
  Future<void> createOrderWithLoyalty({
    required String orderId,
    required Map<String, dynamic> orderData,
    required String userId,
    required int pointsEarned,
    required int pointsRedeemed,
  });

  /// Deletes `users/{userId}` and its known subcollections
  /// (favorites, addresses, notifications). Called before the
  /// Auth account itself is deleted, while the owner is still
  /// signed in and the rules still allow the writes.
  Future<void> deleteUserDocumentTree(String userId);

  /// Stage 3 referral redemption in ONE transaction: validates
  /// the code document, self-referral and one-time guards
  /// against live data, credits the redeemer, and records a
  /// claimable credit under the referrer (rules forbid writing
  /// another user's balance directly). Returns a status string:
  /// success | notFound | selfReferral | alreadyRedeemed.
  Future<String> redeemReferralCode({
    required String userId,
    required String code,
    required int rewardPoints,
  });

  /// Claims all unclaimed referral credits for [userId] into
  /// their loyalty balance in one transaction. Returns the
  /// points claimed (0 when none).
  Future<int> claimReferralCredits(String userId);
}
