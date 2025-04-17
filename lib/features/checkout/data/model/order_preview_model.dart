import 'package:fakahani/features/checkout/data/model/order_product_model.dart';
import 'package:fakahani/features/checkout/domain/entities/order_preview_entity.dart';

class OrderPreviewModel extends OrderPreviewEntity {
  OrderPreviewModel({
    required super.orderId,
    required super.totalPrice,
    required super.status,
    required super.date,
    required super.orderProducts,
  });
factory OrderPreviewModel.fromJson(Map<String, dynamic> json) {
  return OrderPreviewModel(
    orderId: json['orderId'] ?? '',
    totalPrice: (json['totalPrice'] as num?)?.toDouble() ?? 0.0,
    status: json['status'] ?? '',
    date: DateTime.tryParse(json['date'] ?? '') ?? DateTime.now(),
    orderProducts: (json['orderProducts'] as List?)
            ?.map((e) => OrderProductModel.fromJson(e))
            .toList() ??
        [],
  );
}
Map<String, dynamic> toJson() {
  return {
    'orderId': orderId,
    'totalPrice': totalPrice,
    'status': status,
    'date': date.toIso8601String(),
    'orderProducts': orderProducts.map((e) => e.toJson()).toList(),
  };
}

}
