class UserEntity {
  UserEntity({
    required this.name,
    required this.email,
    required this.uId,
    required this.image,
    this.loyaltyPoints = 0,
    this.isAdmin = false,
  });
  late String name;
  late String email;
  late String uId;
  late String image;

  /// Additive loyalty balance; 0 when the user document has
  /// no `loyaltyPoints` field yet.
  int loyaltyPoints;

  /// Additive admin flag; false unless the user document
  /// carries `isAdmin: true` (set manually in Firestore).
  bool isAdmin;
}
