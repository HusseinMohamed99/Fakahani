import 'package:fakahani/features/checkout/domain/entities/shipping_address_entity.dart';

class ShippingAddressModel extends ShippingAddressEntity {
  ShippingAddressModel({
    super.name,
    super.address,
    super.city,
    super.email,
    super.phone,
    super.floar,
    super.floarDetails,
  });

  factory ShippingAddressModel.fromEntity(
    ShippingAddressEntity shippingAddressEntity,
  ) {
    return ShippingAddressModel(
      name: shippingAddressEntity.name,
      address: shippingAddressEntity.address,
      city: shippingAddressEntity.city,
      email: shippingAddressEntity.email,
      phone: shippingAddressEntity.phone,
      floar: shippingAddressEntity.floar,
      floarDetails: shippingAddressEntity.floarDetails,
    );
  }

  factory ShippingAddressModel.fromJson(Map<String, dynamic> json) {
    return ShippingAddressModel(
      name: json['name']?.toString(),
      address: json['address']?.toString(),
      city: json['city']?.toString(),
      email: json['email']?.toString(),
      phone: json['phone']?.toString(),
      floar: json['floar']?.toString(),
      floarDetails: json['floarDetails']?.toString(),
    );
  }

  @override
  String toString() {
    return '$address $city $floar $floarDetails';
  }

  Map<String, String?> toJson() {
    return {
      'name': name,
      'address': address,
      'city': city,
      'email': email,
      'phone': phone,
      'floar': floar,
      'floarDetails': floarDetails,
    };
  }
}
