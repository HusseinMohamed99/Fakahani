import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/logic/product_extras/product_extras.dart';

/// Stage 1 daily-deals pure logic. A deal exists ONLY when the
/// stored product data carries a real discount: an active
/// [ProductEntity.offerPrice] below [ProductEntity.price]
/// (admin-controllable via those existing fields). The seasonal
/// flag alone is not a discount and never becomes one here.

bool hasRealDiscount(ProductEntity product, {DateTime? now}) {
  final offer = product.offerPrice;
  return product.isActive &&
      offer != null &&
      offer > 0 &&
      offer < product.price &&
      hasActiveOffer(product, now: now);
}

/// Whole-percent discount from stored prices, e.g. 25 for
/// 100 -> 75. Null when there is no real discount.
int? discountPercent(ProductEntity product, {DateTime? now}) {
  if (!hasRealDiscount(product, now: now)) return null;
  final percent = (1 - product.offerPrice! / product.price) * 100;
  return percent.round();
}

/// Today's deals: real discounts only, biggest discount first,
/// soonest-ending breaks ties. Empty means the honest empty
/// state shows — discounts are never invented.
List<ProductEntity> dailyDeals(List<ProductEntity> products, {DateTime? now}) {
  final reference = now ?? DateTime.now();
  final deals = products
      .where((p) => hasRealDiscount(p, now: reference))
      .toList();
  deals.sort((a, b) {
    final byDiscount = discountPercent(
      b,
      now: reference,
    )!.compareTo(discountPercent(a, now: reference)!);
    if (byDiscount != 0) return byDiscount;
    final aEnd = a.offerEndsAt;
    final bEnd = b.offerEndsAt;
    if (aEnd == null && bEnd == null) return 0;
    if (aEnd == null) return 1;
    if (bEnd == null) return -1;
    return aEnd.compareTo(bEnd);
  });
  return deals;
}

/// The hourly-deal slot: the real deal ending soonest within
/// today (the current day window). Null when no stored deal
/// ends today — the slot then shows its honest empty message
/// instead of relabeling an ordinary product.
ProductEntity? hourlyDeal(List<ProductEntity> products, {DateTime? now}) {
  final reference = now ?? DateTime.now();
  final endOfDay = DateTime(reference.year, reference.month, reference.day + 1);
  final endingToday = dailyDeals(products, now: reference).where((p) {
    final ends = p.offerEndsAt;
    return ends != null && ends.isAfter(reference) && ends.isBefore(endOfDay);
  }).toList()..sort((a, b) => a.offerEndsAt!.compareTo(b.offerEndsAt!));
  return endingToday.isEmpty ? null : endingToday.first;
}

/// Time left until end of today, for the daily countdown.
/// Never negative.
Duration timeUntilEndOfDay(DateTime now) {
  final end = DateTime(now.year, now.month, now.day + 1);
  final remaining = end.difference(now);
  return remaining.isNegative ? Duration.zero : remaining;
}

/// `HH:MM:SS` countdown label.
String formatCountdown(Duration duration) {
  final total = duration.isNegative ? Duration.zero : duration;
  String two(int value) => value.toString().padLeft(2, '0');
  return '${two(total.inHours)}:${two(total.inMinutes % 60)}:'
      '${two(total.inSeconds % 60)}';
}
