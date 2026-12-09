import 'package:fakahani/core/entities/product_options.dart';
import 'package:fakahani/core/models/product_model.dart';
import 'package:fakahani/features/home/domain/entities/cart_item_entity.dart';

class CartItemModel {
  CartItemModel({
    required this.productModel,
    this.quantity = 1,
    this.ripeness = RipenessChoice.readyToEat,
    this.unit,
    this.unitPrice,
  });

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    if (json['product'] == null) {
      throw ArgumentError('Product data cannot be null');
    }
    return CartItemModel(
      productModel: ProductModel.fromJson(
        Map<String, dynamic>.from(json['product'] as Map),
      ),
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      ripeness: RipenessChoice.parse(json['ripeness']),
      unit: ProductUnit.parse(json['unit']),
      unitPrice: parseOptionalNum(json['unitPrice']),
    );
  }
  final ProductModel productModel;
  int quantity;

  /// Additive line options (see CartItemEntity).
  final RipenessChoice ripeness;
  final ProductUnit? unit;
  final double? unitPrice;

  CartItemEntity toEntity() {
    return CartItemEntity(
      productEntity: productModel.toEntity(),
      quantity: quantity,
      ripeness: ripeness,
      unit: unit,
      unitPrice: unitPrice,
    );
  }

  static CartItemModel fromEntity(CartItemEntity entity) {
    return CartItemModel(
      productModel: ProductModel.fromEntity(entity.productEntity),
      quantity: entity.quantity,
      ripeness: entity.ripeness,
      unit: entity.unit,
      unitPrice: entity.unitPrice,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product': productModel.toJson(),
      'quantity': quantity,
      'ripeness': ripeness.storageValue,
      if (unit != null) 'unit': unit!.storageValue,
      if (unitPrice != null) 'unitPrice': unitPrice,
    };
  }
}
