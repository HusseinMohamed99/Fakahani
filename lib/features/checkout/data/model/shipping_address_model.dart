import 'package:fakahani/features/checkout/domain/entities/shipping_address_entity.dart';

class ShippingAddressModel {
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
  ShippingAddressModel({
    this.name,
    this.address,
    this.city,
    this.email,
    this.phone,
    this.floar,
    this.floarDetails,
  });
  String? name;
  String? address;
  String? city;
  String? email;
  String? phone;
  String? floar;
  String? floarDetails;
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
