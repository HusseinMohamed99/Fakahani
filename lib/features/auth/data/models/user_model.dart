import 'package:fakahani/features/auth/domain/entities/user_entity.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserModel extends UserEntity {
  UserModel({
    required super.name,
    required super.email,
    required super.uId,
    required super.image,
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
      name: json['name'],
      email: json['email'],
      uId: json['uId'],
      image: json['image'],
    );
  }
  factory UserModel.fromEntity(UserEntity userEntity) {
    return UserModel(
      name: userEntity.name,
      email: userEntity.email,
      uId: userEntity.uId,
      image: userEntity.image,
    );
  }
  Map<String, String> toMap() {
    return {'name': name, 'email': email, 'uId': uId, 'image': image};
  }
}
