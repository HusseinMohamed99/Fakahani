import 'package:fakahani/features/checkout/domain/entities/order_status.dart';

/// Post-delivery review rules (pure): a product can be
/// reviewed once per delivered order. The marker key is kept
/// locally and also written on the review itself (`orderId`),
/// so duplicates are prevented on this device and detectable
/// from the product's reviews on any device.

String reviewMarkerKey(String orderId, String productCode) =>
    '$orderId|$productCode';

bool canReviewOrderProduct({
  required OrderStatus status,
  required String orderId,
  required String productCode,
  required Set<String> reviewedKeys,
}) {
  if (status != OrderStatus.delivered) return false;
  if (orderId.trim().isEmpty || productCode.trim().isEmpty) {
    return false;
  }
  return !reviewedKeys.contains(
    reviewMarkerKey(orderId, productCode),
  );
}

/// Distinct product codes of an order, in order, skipping
/// blank codes (one review form per product per order even
/// when the order has several lines of it).
List<String> distinctReviewableCodes(Iterable<String> codes) {
  final seen = <String>{};
  final result = <String>[];
  for (final code in codes) {
    final trimmed = code.trim();
    if (trimmed.isEmpty) continue;
    if (seen.add(trimmed)) result.add(trimmed);
  }
  return result;
}
