import 'package:fakahani/features/checkout/data/model/order_product_model.dart';

class OrderPreviewEntity {
  final String orderId;
  final double totalPrice;
  final String status;
  final DateTime date;
  final List<OrderProductModel> orderProducts;

  OrderPreviewEntity({
    required this.orderId,
    required this.totalPrice,
    required this.status,
    required this.date,
    required this.orderProducts,
  });
}
