import 'package:fakahani/features/auth/domain/entities/user_entity.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserModel extends UserEntity {
  UserModel({
    required super.name,
    required super.email,
    required super.uId,
    required super.image,
    super.loyaltyPoints,
    super.isAdmin,
  });
  factory UserModel.fromFirebaseUser(User user) {
    return UserModel(
      name: user.displayName ?? '',
      email: user.email ?? '',
      uId: user.uid,
      image:
          user.photoURL ??
          'https://wzgwqqmirorunehpxmps.supabase.co/storage/v1/object/public/fruits_images/images/image_avatr.png',
    );
  }
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      uId: json['uId']?.toString() ?? '',
      image: json['image']?.toString() ?? '',
      loyaltyPoints: (json['loyaltyPoints'] as num?)?.toInt() ?? 0,
      isAdmin: json['isAdmin'] == true,
    );
  }
  factory UserModel.fromEntity(UserEntity userEntity) {
    return UserModel(
      name: userEntity.name,
      email: userEntity.email,
      uId: userEntity.uId,
      image: userEntity.image,
      loyaltyPoints: userEntity.loyaltyPoints,
      isAdmin: userEntity.isAdmin,
    );
  }
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'uId': uId,
      'image': image,
      'loyaltyPoints': loyaltyPoints,
    };
  }
}
