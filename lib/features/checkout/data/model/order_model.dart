import 'package:fakahani/features/checkout/data/model/order_product_model.dart';
import 'package:fakahani/features/checkout/data/model/shipping_address_model.dart';
import 'package:fakahani/features/checkout/domain/entities/order_entity.dart';
import 'package:uuid/uuid.dart';

class OrderModel {
  OrderModel({
    required this.totalPrice,
    required this.uId,
    required this.shippingAddressModel,
    required this.orderProductModels,
    required this.paymentMethod,
    required this.orderId,
    this.deliverySlot,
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
  });

  factory OrderModel.fromEntity(OrderEntity orderEntity) => OrderModel(
    orderId: const Uuid().v4(),
    // Final amount the customer pays on delivery:
    // subtotal + fixed 60 delivery fee.
    totalPrice: orderEntity.calculateTotalPriceAfterDiscountAndShipping(),
    uId: orderEntity.userID,
    shippingAddressModel: ShippingAddressModel.fromEntity(
      orderEntity.shippingAddressEntity,
    ),
    orderProductModels: orderEntity.cartEntity.cartItems
        .map((e) => OrderProductModel.fromEntity(cartItemEntity: e))
        .toList(),

    // Cash on delivery is the only payment method.
    paymentMethod: 'Cash',
    deliverySlot: orderEntity.deliverySlot?.id,
    couponCode: orderEntity.couponCode,
    couponDiscount: orderEntity.breakdown.couponDiscount,
    pointsRedeemed: orderEntity.pointsRedeemed,
    pointsEarned: orderEntity.pointsEarned,
    isGift: orderEntity.isGift,
    giftRecipientName: orderEntity.isGift
        ? orderEntity.giftRecipientName?.trim()
        : null,
    giftMessage: orderEntity.isGift ? orderEntity.giftMessage?.trim() : null,
    giftWrapping: orderEntity.isGift && orderEntity.giftWrapping,
    giftWrappingFee: orderEntity.breakdown.giftWrappingFee,
    deliveryZoneId: orderEntity.deliveryZone?.id,
    deliveryZoneNameAr: orderEntity.deliveryZone?.nameAr,
    deliveryZoneNameEn: orderEntity.deliveryZone?.nameEn,
    deliveryZoneFee: orderEntity.deliveryZone == null
        ? null
        : orderEntity.breakdown.deliveryFee,
  );
  final double totalPrice;
  final String uId;
  final ShippingAddressModel shippingAddressModel;
  final List<OrderProductModel> orderProductModels;
  final String paymentMethod;
  final String orderId;

  /// Additive optional field (e.g. 'today_9_12'); absent on
  /// orders placed before delivery slots existed.
  final String? deliverySlot;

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

  /// Delivery fee actually charged for the chosen zone
  /// (0 when the zone's free threshold applied).
  final double? deliveryZoneFee;

  Map<String, dynamic> toJson() => {
    'orderId': orderId,
    'totalPrice': totalPrice,
    'uId': uId,
    'status': 'pending',
    'date': DateTime.now().toString(),
    'shippingAddressModel': shippingAddressModel.toJson(),
    'orderProducts': orderProductModels.map((e) => e.toJson()).toList(),
    'paymentMethod': paymentMethod,
    if (deliverySlot != null) 'deliverySlot': deliverySlot,
    if (couponCode != null && couponDiscount > 0) 'couponCode': couponCode,
    if (couponDiscount > 0) 'couponDiscount': couponDiscount,
    'pointsRedeemed': pointsRedeemed,
    'pointsEarned': pointsEarned,
    'isGift': isGift,
    if (isGift && (giftRecipientName ?? '').isNotEmpty)
      'giftRecipientName': giftRecipientName,
    if (isGift && (giftMessage ?? '').isNotEmpty) 'giftMessage': giftMessage,
    'giftWrapping': giftWrapping,
    if (giftWrappingFee > 0) 'giftWrappingFee': giftWrappingFee,
    if (deliveryZoneId != null) 'deliveryZoneId': deliveryZoneId,
    if (deliveryZoneNameAr != null && deliveryZoneNameAr!.isNotEmpty)
      'deliveryZoneNameAr': deliveryZoneNameAr,
    if (deliveryZoneNameEn != null && deliveryZoneNameEn!.isNotEmpty)
      'deliveryZoneNameEn': deliveryZoneNameEn,
    if (deliveryZoneFee != null) 'deliveryZoneFee': deliveryZoneFee,
  };
}
