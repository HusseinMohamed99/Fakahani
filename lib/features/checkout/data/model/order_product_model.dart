import 'package:fakahani/core/entities/product_options.dart';
import 'package:fakahani/features/home/domain/entities/cart_item_entity.dart';

class OrderProductModel {
  factory OrderProductModel.fromEntity({
    required CartItemEntity cartItemEntity,
  }) {
    return OrderProductModel(
      name: cartItemEntity.productEntity.name,
      code: cartItemEntity.productEntity.code,
      // imageURL is nullable (a product may have no image);
      // never crash order placement over a missing image.
      imageUrl: cartItemEntity.productEntity.imageURL ?? '',
      // The charged unit price snapshot (chosen unit / live
      // offer), not necessarily the catalogue price.
      price: cartItemEntity.effectiveUnitPrice,
      quantity: cartItemEntity.quantity,
      ripeness: cartItemEntity.ripeness,
      unit: cartItemEntity.effectiveUnit,
    );
  }

  factory OrderProductModel.fromJson(Map<String, dynamic> json) {
    return OrderProductModel(
      name: json['name']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      imageUrl: json['imageUrl']?.toString() ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0,
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      ripeness: RipenessChoice.parse(json['ripeness']),
      unit: ProductUnit.parse(json['unit']),
    );
  }

  OrderProductModel({
    required this.name,
    required this.code,
    required this.imageUrl,
    required this.price,
    required this.quantity,
    this.ripeness = RipenessChoice.readyToEat,
    this.unit,
  });

  final String name;
  final String code;
  final String imageUrl;
  final double price;
  final int quantity;

  /// Additive snapshot of the chosen ripeness/unit; absent on
  /// orders placed before Phase 4 PR3 (reads as ready/kg).
  final RipenessChoice ripeness;
  final ProductUnit? unit;

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'code': code,
      'imageUrl': imageUrl,
      'price': price,
      'quantity': quantity,
      'ripeness': ripeness.storageValue,
      if (unit != null) 'unit': unit!.storageValue,
    };
  }
}
