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
    orderProductModels:
        orderEntity.cartEntity.cartItems
            .map((e) => OrderProductModel.fromEntity(cartItemEntity: e))
            .toList(),

    // Cash on delivery is the only payment method.
    paymentMethod: 'Cash',
    deliverySlot: orderEntity.deliverySlot?.id,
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
  };
}
