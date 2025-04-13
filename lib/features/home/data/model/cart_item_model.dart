import 'package:fakahani/core/models/product_model.dart';
import 'package:fakahani/features/home/domain/entities/cart_item_entity.dart';

class CartItemModel {
  final ProductModel productModel;
  int quantity;

  CartItemModel({required this.productModel, this.quantity = 1});

  // Convert the CartItemModel to CartItemEntity
  CartItemEntity toEntity() {
    return CartItemEntity(
      productEntity: productModel.toEntity(),
      quantity: quantity,
    );
  }

  // Convert CartItemEntity to CartItemModel
  static CartItemModel fromEntity(CartItemEntity entity) {
    return CartItemModel(
      productModel: ProductModel.fromEntity(entity.productEntity),
      quantity: entity.quantity,
    );
  }

  // Convert CartItemModel to JSON
  Map<String, dynamic> toJson() {
    return {
      'product': productModel.toJson(),
      'quantity': quantity,
    };
  }

  // Convert CartItemModel from JSON
  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    if (json['product'] == null) {
      throw ArgumentError('Product data cannot be null');
    }
    return CartItemModel(
      productModel: ProductModel.fromJson(json['product']),
      quantity: json['quantity'] ?? 1,  // Ensure quantity has a default value
    );
  }
}
