import 'package:fakahani/features/checkout/data/model/order_product_model.dart';
import 'package:fakahani/features/checkout/data/model/shipping_address_model.dart';
import 'package:fakahani/features/checkout/domain/entities/order_entity.dart';

class OrderModel {

  OrderModel({
    required this.totalPrice,
    required this.uId,
    required this.shippingAddressModel,
    required this.orderProductModels,
    required this.paymentMethod,
  });

  factory OrderModel.fromEntity(OrderEntity orderEntity) => OrderModel(
    totalPrice: orderEntity.cartEntity.calculateTotalPrice(),
    uId: orderEntity.userID,
    shippingAddressModel: ShippingAddressModel.fromEntity(
      orderEntity.shippingAddressEntity!,
    ),
    orderProductModels:
        orderEntity.cartEntity.cartItems
            .map((e) => OrderProductModel.fromEntity(cartItemEntity: e))
            .toList(),

    paymentMethod:
        orderEntity.payWithCash!
            ? 'الدفع عند الاستلام'
            : 'الدفع عند التسليم',
  );
  final double totalPrice;
  final String uId;
  final ShippingAddressModel shippingAddressModel;
  final List<OrderProductModel> orderProductModels;
  final String paymentMethod;

  toJson() => {
    'totalPrice': totalPrice,
    'uId': uId,
    'shippingAddressModel': shippingAddressModel.toJson(),
    'orderProductModels': orderProductModels.map((e) => e.toJson()).toList(),
    'paymentMethod': paymentMethod,
  };
}
