import 'package:fakahani/features/checkout/domain/entities/shipping_address_entity.dart';
import 'package:fakahani/features/home/domain/entities/cart_entity.dart';

class OrderEntity {
  OrderEntity(this.cartEntity, {this.payWithCash, required this.userID});

  final CartEntity cartEntity;
  bool? payWithCash;
  ShippingAddressEntity? shippingAddressEntity = ShippingAddressEntity();
  final String userID;
}
