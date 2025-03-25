import 'package:fakahani/features/checkout/domain/entities/paypal_payment_entity/item.dart';
import 'package:fakahani/features/home/domain/entities/cart_item_entity.dart';

class ItemList {

  ItemList({this.items});

  factory ItemList.fromEntity({required List<CartItemEntity> items}) {
    return ItemList(items: items.map(ItemEntity.fromEntity).toList());
  }
  List<ItemEntity>? items;

  Map<String, dynamic> toJson() => {
    'items': items?.map((e) => e.toJson()).toList(),
  };
}
