import 'package:fakahani/features/checkout/domain/entities/shipping_address_entity.dart';

/// One locally saved delivery address.
///
/// Stored as JSON in SharedPreferences via CachingHelper (no new
/// Firebase wiring). [id] is stable across edits so selection and
/// CRUD never depend on list position.
class SavedAddress {
  const SavedAddress({
    required this.id,
    required this.name,
    required this.phone,
    required this.address,
    required this.city,
    this.email = '',
    this.floor = '',
    this.floorDetails = '',
  });

  factory SavedAddress.fromJson(Map<String, dynamic> json) {
    return SavedAddress(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      address: (json['address'] ?? '').toString(),
      city: (json['city'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      floor: (json['floor'] ?? '').toString(),
      floorDetails: (json['floorDetails'] ?? '').toString(),
    );
  }

  final String id;
  final String name;
  final String phone;
  final String address;
  final String city;
  final String email;
  final String floor;
  final String floorDetails;

  /// Required-field validation shared by the address form and the
  /// store: name, phone, address and city must be non-empty.
  bool get isValid =>
      name.trim().isNotEmpty &&
      phone.trim().isNotEmpty &&
      address.trim().isNotEmpty &&
      city.trim().isNotEmpty;

  /// One-line summary for list rows and the order summary.
  String get summary => [
        address.trim(),
        city.trim(),
        if (floor.trim().isNotEmpty) floor.trim(),
        if (floorDetails.trim().isNotEmpty) floorDetails.trim(),
      ].where((part) => part.isNotEmpty).join(', ');

  ShippingAddressEntity toShippingAddressEntity() {
    return ShippingAddressEntity(
      name: name.trim(),
      phone: phone.trim(),
      address: address.trim(),
      city: city.trim(),
      email: email.trim(),
      floar: floor.trim(),
      floarDetails: floorDetails.trim(),
    );
  }

  SavedAddress copyWith({
    String? name,
    String? phone,
    String? address,
    String? city,
    String? email,
    String? floor,
    String? floorDetails,
  }) {
    return SavedAddress(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      city: city ?? this.city,
      email: email ?? this.email,
      floor: floor ?? this.floor,
      floorDetails: floorDetails ?? this.floorDetails,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'address': address,
        'city': city,
        'email': email,
        'floor': floor,
        'floorDetails': floorDetails,
      };

  @override
  bool operator ==(Object other) =>
      other is SavedAddress &&
      other.id == id &&
      other.name == name &&
      other.phone == phone &&
      other.address == address &&
      other.city == city &&
      other.email == email &&
      other.floor == floor &&
      other.floorDetails == floorDetails;

  @override
  int get hashCode => Object.hash(
        id,
        name,
        phone,
        address,
        city,
        email,
        floor,
        floorDetails,
      );
}
