import 'package:fakahani/core/helpers/constants/keys.dart';
import 'package:fakahani/core/networking/cache/caching_helper.dart';
import 'package:fakahani/features/review/domain/review_eligibility.dart';

/// Local marker of products already reviewed per delivered
/// order (`orderId|productCode`), so the review form never
/// offers a duplicate on this device. The review itself also
/// carries `orderId`, which covers other devices.
class ReviewedOrdersStore {
  const ReviewedOrdersStore();

  Set<String> read() {
    if (!CachingHelper.isInitialized) return {};
    try {
      final raw = CachingHelper.getData<List<String>>(
        SharedPrefKeys.reviewedOrderProducts,
      );
      return raw?.toSet() ?? {};
    } catch (_) {
      return {};
    }
  }

  Future<void> markReviewed({
    required String orderId,
    required String productCode,
  }) async {
    final keys = read()
      ..add(reviewMarkerKey(orderId, productCode));
    await CachingHelper.setData(
      SharedPrefKeys.reviewedOrderProducts,
      keys.toList(),
    );
  }
}
