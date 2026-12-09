import 'package:equatable/equatable.dart';
import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/entities/product_options.dart';
import 'package:fakahani/core/logic/product_extras/product_extras.dart';

class CartItemEntity extends Equatable {
  CartItemEntity({
    required this.productEntity,
    this.quantity = 1,
    this.ripeness = RipenessChoice.readyToEat,
    this.unit,
    this.unitPrice,
  });
  final ProductEntity productEntity;
  int quantity;

  /// Additive: how ripe the customer wants this line.
  /// Defaults to ready-to-eat, as every existing flow behaved.
  final RipenessChoice ripeness;

  /// Additive: chosen selling unit; null means the product's
  /// default unit.
  final ProductUnit? unit;

  /// Additive: unit price snapshot chosen at add-to-cart
  /// (per-kg/per-piece or a live offer price). Null falls back
  /// to the product's current effective price.
  final double? unitPrice;

  ProductUnit get effectiveUnit => unit ?? productEntity.defaultUnit;

  double get effectiveUnitPrice =>
      unitPrice ?? effectivePrice(productEntity);

  /// Identity of a cart line: same product with a different
  /// ripeness or unit is a separate line.
  String get lineKey =>
      '${productEntity.code}|${ripeness.storageValue}'
      '|${effectiveUnit.storageValue}';

  bool sameLineAs(CartItemEntity other) => lineKey == other.lineKey;

  void increaseQuantity() => quantity++;

  double calculateTotalPrice() {
    return effectiveUnitPrice * quantity.toDouble();
  }

  CartItemEntity copyWithQuantity(int newQuantity) {
    return CartItemEntity(
      productEntity: productEntity,
      quantity: newQuantity,
      ripeness: ripeness,
      unit: unit,
      unitPrice: unitPrice,
    );
  }

  @override
  List<Object?> get props => [lineKey];
}
