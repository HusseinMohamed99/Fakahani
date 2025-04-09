import 'package:fakahani/features/profile/domain/entities/user_entity.dart';
import 'package:fakahani/features/profile/domain/repos/profile_repo.dart';

class ProfileRepoImpl implements ProfileRepo {
  @override
  Future<UserEntity> getProfile() async {
    // simulate API or Firebase
    return UserEntity(name: 'Ahmed', email: 'ahmed@example.com');
  }

  @override
  Future<void> updateProfile({required String name}) async {
    await Future.delayed(const Duration(seconds: 1));
    print("Updated name to $name");
  }

  @override
  Future<void> changePassword({required String oldPassword, required String newPassword}) async {
    await Future.delayed(const Duration(seconds: 1));
    print("Password changed");
  }
}