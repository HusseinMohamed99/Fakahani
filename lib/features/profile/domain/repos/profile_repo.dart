import 'package:fakahani/features/auth/domain/entities/user_entity.dart';


abstract class ProfileRepo {
  Future<UserEntity> getProfile(String userId);
  Future<void> updateProfile(UserEntity user);
  Future<void> changePassword(String newPassword);
}