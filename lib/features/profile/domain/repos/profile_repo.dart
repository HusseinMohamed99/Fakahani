import 'package:fakahani/features/profile/domain/entities/user_entity.dart';

abstract class ProfileRepo {
  Future<UserEntity> getProfile();
  Future<void> updateProfile({required String name});
  Future<void> changePassword({required String oldPassword, required String newPassword});
}