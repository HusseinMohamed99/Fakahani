import 'package:fakahani/features/checkout/domain/entities/order_entity.dart';

class DetailsEntity {

  factory DetailsEntity.fromEntity(OrderEntity entity) => DetailsEntity(
        subtotal: entity.cartEntity.calculateTotalPrice().toString(),
        shipping: entity.calculateShippingCost().toString(),
        shippingDiscount: entity.calcualteShippingDiscount(),
      );

  DetailsEntity({this.subtotal, this.shipping, this.shippingDiscount});
  String? subtotal;
  String? shipping;
  double? shippingDiscount;

  Map<String, dynamic> toJson() => {
        'subtotal': subtotal,
        'shipping': shipping,
        'shipping_discount': shippingDiscount,
      };
}