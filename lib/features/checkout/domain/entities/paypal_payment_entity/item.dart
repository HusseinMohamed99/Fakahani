import 'package:fakahani/core/helpers/functions/get_currency.dart';
import 'package:fakahani/features/home/domain/entities/cart_item_entity.dart';

class ItemEntity {

  ItemEntity({this.name, this.quantity, this.price, this.currency});

  factory ItemEntity.fromEntity(CartItemEntity itemEntity) {
    return ItemEntity(
      name: itemEntity.productEntity.name,
      quantity: itemEntity.quantity,
      price: itemEntity.productEntity.price.toString(),
      currency: getCurrency(),
    );
  }
  String? name;
  int? quantity;
  String? price;
  String? currency;

  Map<String, dynamic> toJson() => {
        'name': name,
        'quantity': quantity,
        'price': price,
        'currency': currency,
      };
}