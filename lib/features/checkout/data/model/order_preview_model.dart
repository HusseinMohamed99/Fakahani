import 'package:fakahani/features/checkout/data/model/order_product_model.dart';
import 'package:fakahani/features/checkout/data/model/shipping_address_model.dart';
import 'package:fakahani/features/checkout/domain/entities/courier_info.dart';
import 'package:fakahani/features/checkout/domain/entities/order_preview_entity.dart';

class OrderPreviewModel extends OrderPreviewEntity {
  OrderPreviewModel({
    required super.orderId,
    required super.totalPrice,
    required super.status,
    required super.date,
    required super.orderProducts,
    super.shippingAddress,
    super.deliverySlotId,
    super.addressNote,
    super.paymentMethod,
    super.statusUpdatedAt,
    super.couponCode,
    super.couponDiscount,
    super.pointsRedeemed,
    super.pointsEarned,
    super.isGift,
    super.giftRecipientName,
    super.giftMessage,
    super.giftWrapping,
    super.giftWrappingFee,
    super.deliveryZoneId,
    super.deliveryZoneNameAr,
    super.deliveryZoneNameEn,
    super.deliveryZoneFee,
    super.userId,
    super.courier,
  });

  factory OrderPreviewModel.fromJson(Map<String, dynamic> json) {
    final addressJson = json['shippingAddressModel'];
    return OrderPreviewModel(
      orderId: json['orderId']?.toString() ?? '',
      totalPrice: (json['totalPrice'] as num?)?.toDouble() ?? 0.0,
      status: json['status']?.toString() ?? '',
      date: DateTime.tryParse(json['date']?.toString() ?? '') ?? DateTime.now(),
      orderProducts:
          (json['orderProducts'] as List?)
              ?.whereType<Map<dynamic, dynamic>>()
              .map(
                (e) => OrderProductModel.fromJson(Map<String, dynamic>.from(e)),
              )
              .toList() ??
          [],
      shippingAddress: addressJson is Map
          ? ShippingAddressModel.fromJson(
              Map<String, dynamic>.from(addressJson),
            )
          : null,
      deliverySlotId: json['deliverySlot']?.toString(),
      addressNote: json['addressNote']?.toString(),
      paymentMethod: json['paymentMethod']?.toString(),
      statusUpdatedAt: DateTime.tryParse(
        json['statusUpdatedAt']?.toString() ?? '',
      ),
      couponCode: json['couponCode']?.toString(),
      couponDiscount: (json['couponDiscount'] as num?)?.toDouble() ?? 0,
      pointsRedeemed: (json['pointsRedeemed'] as num?)?.toInt() ?? 0,
      pointsEarned: (json['pointsEarned'] as num?)?.toInt() ?? 0,
      isGift: json['isGift'] == true,
      giftRecipientName: json['giftRecipientName']?.toString(),
      giftMessage: json['giftMessage']?.toString(),
      giftWrapping: json['giftWrapping'] == true,
      giftWrappingFee: (json['giftWrappingFee'] as num?)?.toDouble() ?? 0,
      deliveryZoneId: json['deliveryZoneId']?.toString(),
      deliveryZoneNameAr: json['deliveryZoneNameAr']?.toString(),
      deliveryZoneNameEn: json['deliveryZoneNameEn']?.toString(),
      deliveryZoneFee: (json['deliveryZoneFee'] as num?)?.toDouble(),
      userId: json['userId']?.toString() ?? json['uId']?.toString() ?? '',
      courier: CourierInfo.fromJson(json),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'orderId': orderId,
      'totalPrice': totalPrice,
      'status': status,
      'date': date.toIso8601String(),
      'orderProducts': orderProducts.map((e) => e.toJson()).toList(),
      if (deliverySlotId != null) 'deliverySlot': deliverySlotId,
      if (addressNote != null) 'addressNote': addressNote,
      if (paymentMethod != null) 'paymentMethod': paymentMethod,
      if (statusUpdatedAt != null)
        'statusUpdatedAt': statusUpdatedAt!.toIso8601String(),
      if (couponCode != null) 'couponCode': couponCode,
      if (couponDiscount > 0) 'couponDiscount': couponDiscount,
      'pointsRedeemed': pointsRedeemed,
      'pointsEarned': pointsEarned,
      'isGift': isGift,
      if (giftRecipientName != null) 'giftRecipientName': giftRecipientName,
      if (giftMessage != null) 'giftMessage': giftMessage,
      'giftWrapping': giftWrapping,
      if (giftWrappingFee > 0) 'giftWrappingFee': giftWrappingFee,
      if (deliveryZoneId != null) 'deliveryZoneId': deliveryZoneId,
      if (deliveryZoneNameAr != null) 'deliveryZoneNameAr': deliveryZoneNameAr,
      if (deliveryZoneNameEn != null) 'deliveryZoneNameEn': deliveryZoneNameEn,
      if (deliveryZoneFee != null) 'deliveryZoneFee': deliveryZoneFee,
      if (userId.isNotEmpty) 'userId': userId,
      ...courier.toJson(),
    };
  }
}
