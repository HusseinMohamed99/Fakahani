class ShippingAddressEntity {
  ShippingAddressEntity({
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
}
