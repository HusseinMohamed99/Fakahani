import 'package:fakahani/features/checkout/data/model/order_product_model.dart';
import 'package:fakahani/features/checkout/domain/entities/courier_info.dart';
import 'package:fakahani/features/checkout/domain/entities/order_status.dart';
import 'package:fakahani/features/checkout/domain/entities/shipping_address_entity.dart';
import 'package:fakahani/features/home/domain/entities/cart_entity.dart';

/// A placed order as read back from Firestore. The original
/// fields are unchanged; Phase 4 adds optional, additive fields
/// (address, delivery slot, note, status timestamp) that are
/// simply absent on orders placed before they existed.
class OrderPreviewEntity {
  OrderPreviewEntity({
    required this.orderId,
    required this.totalPrice,
    required this.status,
    required this.date,
    required this.orderProducts,
    this.shippingAddress,
    this.deliverySlotId,
    this.addressNote,
    this.paymentMethod,
    this.statusUpdatedAt,
    this.couponCode,
    this.couponDiscount = 0,
    this.pointsRedeemed = 0,
    this.pointsEarned = 0,
    this.isGift = false,
    this.giftRecipientName,
    this.giftMessage,
    this.giftWrapping = false,
    this.giftWrappingFee = 0,
    this.deliveryZoneId,
    this.deliveryZoneNameAr,
    this.deliveryZoneNameEn,
    this.deliveryZoneFee,
    this.userId = '',
    this.courier = const CourierInfo(),
  });

  final String orderId;
  final double totalPrice;

  /// Raw status string as stored; use [orderStatus] in the UI.
  final String status;
  final DateTime date;
  final List<OrderProductModel> orderProducts;
  final ShippingAddressEntity? shippingAddress;

  /// Additive optional field, e.g. `today_9_12`.
  final String? deliverySlotId;

  /// Additive optional free-text note for the courier, editable
  /// before preparation starts.
  final String? addressNote;

  /// Always cash on delivery today; kept for display honesty.
  final String? paymentMethod;

  /// Additive optional timestamp of the last status change.
  final DateTime? statusUpdatedAt;

  /// Additive Phase 4 PR2 fields; absent on older orders.
  final String? couponCode;
  final double couponDiscount;
  final int pointsRedeemed;
  final int pointsEarned;
  final bool isGift;
  final String? giftRecipientName;
  final String? giftMessage;

  /// Stage 4 additive fields; absent on older orders.
  final bool giftWrapping;
  final double giftWrappingFee;
  final String? deliveryZoneId;
  final String? deliveryZoneNameAr;
  final String? deliveryZoneNameEn;
  final double? deliveryZoneFee;

  /// Owner uid (`userId`, falling back to historic `uId`).
  /// Empty only on malformed/legacy documents.
  final String userId;

  /// Stage 5 courier assignment for live tracking.
  final CourierInfo courier;

  String? deliveryZoneNameFor({required bool isArabic}) {
    final primary = isArabic ? deliveryZoneNameAr : deliveryZoneNameEn;
    if (primary != null && primary.isNotEmpty) return primary;
    final fallback = isArabic ? deliveryZoneNameEn : deliveryZoneNameAr;
    return (fallback == null || fallback.isEmpty) ? null : fallback;
  }

  OrderStatus get orderStatus => OrderStatus.parse(status);

  bool get canCancel => orderStatus.canCancel;
  bool get canEdit => orderStatus.canEdit;

  int get totalQuantity =>
      orderProducts.fold(0, (sum, product) => sum + product.quantity);

  double get subtotal => orderProducts.fold(
    0,
    (sum, product) => sum + product.price * product.quantity,
  );

  /// The delivery fee inside [totalPrice]: the stored zone
  /// fee when the order chose a zone, otherwise derived so
  /// the breakdown sums to the stored total even for older
  /// orders (gift-wrapping fee excluded from the derivation).
  double get deliveryFee {
    final stored = deliveryZoneFee;
    if (stored != null) return stored;
    final payable = subtotal - couponDiscount - pointsRedeemed;
    final derived = totalPrice - (payable > 0 ? payable : 0) - giftWrappingFee;
    return derived >= 0 ? derived : CartEntity.deliveryFee;
  }

  OrderPreviewEntity copyWith({
    String? status,
    String? deliverySlotId,
    String? addressNote,
    DateTime? statusUpdatedAt,
  }) {
    return OrderPreviewEntity(
      orderId: orderId,
      totalPrice: totalPrice,
      status: status ?? this.status,
      date: date,
      orderProducts: orderProducts,
      shippingAddress: shippingAddress,
      deliverySlotId: deliverySlotId ?? this.deliverySlotId,
      addressNote: addressNote ?? this.addressNote,
      paymentMethod: paymentMethod,
      statusUpdatedAt: statusUpdatedAt ?? this.statusUpdatedAt,
      couponCode: couponCode,
      couponDiscount: couponDiscount,
      pointsRedeemed: pointsRedeemed,
      pointsEarned: pointsEarned,
      isGift: isGift,
      giftRecipientName: giftRecipientName,
      giftMessage: giftMessage,
      giftWrapping: giftWrapping,
      giftWrappingFee: giftWrappingFee,
      deliveryZoneId: deliveryZoneId,
      deliveryZoneNameAr: deliveryZoneNameAr,
      deliveryZoneNameEn: deliveryZoneNameEn,
      deliveryZoneFee: deliveryZoneFee,
      userId: userId,
      courier: courier,
    );
  }
}
