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

  /// Required for placing an order: name, phone, address, city.
  bool get isComplete =>
      (name?.trim().isNotEmpty ?? false) &&
      (phone?.trim().isNotEmpty ?? false) &&
      (address?.trim().isNotEmpty ?? false) &&
      (city?.trim().isNotEmpty ?? false);

  String get summary => [
        address?.trim() ?? '',
        city?.trim() ?? '',
        floar?.trim() ?? '',
        floarDetails?.trim() ?? '',
      ].where((part) => part.isNotEmpty).join(', ');

  @override
  String toString() => summary;
}
