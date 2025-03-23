import 'package:fakahani/features/checkout/domain/entities/shipping_address_entity.dart';
import 'package:fakahani/features/home/domain/entities/cart_item_entity.dart';

class OrderEntity {
  OrderEntity(this.cartItems, {this.payWithCash, this.shippingAddressEntity});

  final List<CartItemEntity> cartItems;
  final bool? payWithCash;
  final ShippingAddressEntity? shippingAddressEntity;
}
