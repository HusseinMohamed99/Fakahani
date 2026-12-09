class UserEntity {
  UserEntity({
    required this.name,
    required this.email,
    required this.uId,
    required this.image,
    this.loyaltyPoints = 0,
  });
  late String name;
  late String email;
  late String uId;
  late String image;

  /// Additive loyalty balance; 0 when the user document has
  /// no `loyaltyPoints` field yet.
  int loyaltyPoints;
}
