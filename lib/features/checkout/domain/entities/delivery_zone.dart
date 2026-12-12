import 'package:fakahani/features/checkout/domain/entities/delivery_slot.dart';
import 'package:fakahani/features/home/domain/entities/cart_entity.dart';

/// Admin-defined delivery zone (Stage 4), stored in the
/// Firestore `delivery_zones` collection.
///
/// Document fields: `id`, `nameAr`, `nameEn`, `fee` (EGP),
/// `freeThreshold` (EGP; 0 or absent = delivery is never
/// free in this zone), `slots` (delivery-slot ids such as
/// `today_9_12`; empty = every slot), `isActive`,
/// `sortOrder`.
///
/// When no zone is chosen at checkout, the historic rule
/// applies exactly: 60 EGP, free at subtotal >= 1500 (or the
/// loyalty-tier threshold), and a coupon always cancels free
/// delivery. When a zone is chosen, the zone's own fee and
/// free threshold govern — with the same coupon exception.
class DeliveryZone {
  const DeliveryZone({
    required this.id,
    this.nameAr = '',
    this.nameEn = '',
    required this.fee,
    this.freeThreshold = 0,
    this.slots = const <String>[],
    this.isActive = true,
    this.sortOrder = 0,
  });

  factory DeliveryZone.fromJson(
    Map<String, dynamic> json, {
    String? documentId,
  }) {
    double parseNum(Object? value) {
      if (value is num) return value.toDouble();
      return double.tryParse(value?.toString().trim() ?? '') ?? 0;
    }

    final rawSlots = json['slots'];
    return DeliveryZone(
      id:
          (json['id']?.toString().trim().isNotEmpty == true
                  ? json['id'].toString().trim()
                  : (documentId ?? ''))
              .trim(),
      nameAr: json['nameAr']?.toString().trim() ?? '',
      nameEn: json['nameEn']?.toString().trim() ?? '',
      fee: parseNum(json['fee']) < 0 ? 0 : parseNum(json['fee']),
      freeThreshold: parseNum(json['freeThreshold']) < 0
          ? 0
          : parseNum(json['freeThreshold']),
      slots: rawSlots is List
          ? rawSlots
                .map((slot) => slot.toString().trim())
                .where((slot) => slot.isNotEmpty)
                .toList()
          : const <String>[],
      isActive: json['isActive'] != false,
      sortOrder:
          (json['sortOrder'] as num?)?.toInt() ??
          int.tryParse(json['sortOrder']?.toString() ?? '') ??
          0,
    );
  }

  final String id;
  final String nameAr;
  final String nameEn;

  /// Delivery fee in EGP for this zone.
  final double fee;

  /// Subtotal (EGP) at/above which delivery is free in this
  /// zone without a coupon. 0 = never free.
  final double freeThreshold;

  /// Allowed delivery-slot ids; empty means every slot.
  final List<String> slots;
  final bool isActive;
  final int sortOrder;

  String nameFor({required bool isArabic}) {
    final primary = isArabic ? nameAr : nameEn;
    if (primary.isNotEmpty) return primary;
    final fallback = isArabic ? nameEn : nameAr;
    return fallback.isNotEmpty ? fallback : id;
  }

  bool get hasName => nameAr.isNotEmpty || nameEn.isNotEmpty;

  /// This zone's delivery fee for [subtotal]. A coupon
  /// cancels free delivery here exactly like the standard
  /// rule; an empty cart never pays a fee.
  double feeFor({required double subtotal, bool hasCoupon = false}) {
    if (subtotal <= 0) return 0;
    if (!hasCoupon && freeThreshold > 0 && subtotal >= freeThreshold) {
      return 0;
    }
    return fee;
  }

  bool allowsSlot(String slotId) => slots.isEmpty || slots.contains(slotId);

  /// The bookable slots in this zone: [available] narrowed to
  /// the zone's list. Empty when the zone only allows slots
  /// whose windows already passed today — the UI says so
  /// honestly instead of silently offering other slots.
  List<DeliverySlot> filterSlots(List<DeliverySlot> available) {
    if (slots.isEmpty) return available;
    return available.where((slot) => slots.contains(slot.id)).toList();
  }

  DeliveryZone copyWith({bool? isActive}) {
    return DeliveryZone(
      id: id,
      nameAr: nameAr,
      nameEn: nameEn,
      fee: fee,
      freeThreshold: freeThreshold,
      slots: slots,
      isActive: isActive ?? this.isActive,
      sortOrder: sortOrder,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'nameAr': nameAr,
    'nameEn': nameEn,
    'fee': fee,
    'freeThreshold': freeThreshold,
    'slots': slots,
    'isActive': isActive,
    'sortOrder': sortOrder,
  };
}

/// Zones the checkout picker may offer, in admin order.
/// Inactive or nameless zones never reach the customer.
List<DeliveryZone> activeZones(List<DeliveryZone> zones) {
  final active = zones.where((zone) => zone.isActive && zone.hasName).toList()
    ..sort((a, b) {
      final byOrder = a.sortOrder.compareTo(b.sortOrder);
      if (byOrder != 0) return byOrder;
      return a.id.compareTo(b.id);
    });
  return active;
}

/// All zones in admin order (including inactive ones).
List<DeliveryZone> sortedZones(List<DeliveryZone> zones) {
  return [...zones]..sort((a, b) {
    final byOrder = a.sortOrder.compareTo(b.sortOrder);
    if (byOrder != 0) return byOrder;
    return a.id.compareTo(b.id);
  });
}

/// The one delivery-fee rule for checkout: a chosen [zone]
/// governs with its own values; no zone means the existing
/// standard rule exactly (60 EGP, free at >= 1500 or the
/// loyalty [freeThreshold], coupon cancels free delivery).
double deliveryFeeWithZone({
  required double subtotal,
  bool hasCoupon = false,
  DeliveryZone? zone,
  double? freeThreshold,
}) {
  if (zone != null) {
    return zone.feeFor(subtotal: subtotal, hasCoupon: hasCoupon);
  }
  return CartEntity.deliveryFeeFor(
    subtotal: subtotal,
    hasCoupon: hasCoupon,
    freeThreshold: freeThreshold,
  );
}
