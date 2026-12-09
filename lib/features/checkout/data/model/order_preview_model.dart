import 'package:fakahani/features/checkout/data/model/order_product_model.dart';
import 'package:fakahani/features/checkout/data/model/shipping_address_model.dart';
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
  });

  factory OrderPreviewModel.fromJson(Map<String, dynamic> json) {
    final addressJson = json['shippingAddressModel'];
    return OrderPreviewModel(
      orderId: json['orderId']?.toString() ?? '',
      totalPrice: (json['totalPrice'] as num?)?.toDouble() ?? 0.0,
      status: json['status']?.toString() ?? '',
      date: DateTime.tryParse(json['date']?.toString() ?? '') ??
          DateTime.now(),
      orderProducts: (json['orderProducts'] as List?)
              ?.whereType<Map<dynamic, dynamic>>()
              .map(
                (e) => OrderProductModel.fromJson(
                  Map<String, dynamic>.from(e),
                ),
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
      statusUpdatedAt:
          DateTime.tryParse(json['statusUpdatedAt']?.toString() ?? ''),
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
    };
  }
}
