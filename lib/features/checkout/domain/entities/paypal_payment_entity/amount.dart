
import 'package:fakahani/core/helpers/functions/get_currency.dart';
import 'package:fakahani/features/checkout/domain/entities/order_entity.dart';
import 'package:fakahani/features/checkout/domain/entities/paypal_payment_entity/details.dart';

class Amount {

  factory Amount.fromEntity(OrderEntity entity) {
    return Amount(
      total: entity.calculateTotalPriceAfterDiscountAndShipping().toString(),
      currency: getCurrency(),
      details: DetailsEntity.fromEntity(entity),
    );
  }

  Amount({this.total, this.currency, this.details});
  String? total;
  String? currency;
  DetailsEntity? details;

  Map<String, Object?> toJson() => {
        'total': total,
        'currency': currency,
        'details': details!.toJson(),
      };
}