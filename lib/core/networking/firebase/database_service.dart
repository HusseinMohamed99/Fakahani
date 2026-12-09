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

  Future<void> updateFavoriteStatus({
    required String productId,
    required bool isFavorite,
  });
}
