import 'package:fakahani/core/helpers/constants/firebase_endpoints.dart';
import 'package:fakahani/core/networking/firebase/database_service.dart';
import 'package:fakahani/core/networking/firebase/firestore_services.dart';
import 'package:fakahani/features/auth/data/models/user_model.dart';
import 'package:fakahani/features/auth/domain/entities/user_entity.dart';
import 'package:fakahani/features/profile/domain/repos/profile_repo.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProfileRepoImpl implements ProfileRepo {
  ProfileRepoImpl(this.databaseServices);
  final DatabaseServices databaseServices;

  @override
  Future<UserEntity> getProfile(String userId) async {
    final data = await databaseServices.getData(
      path: FirebaseEndpoints.usersCollection,
      documentID: userId,
    );

    if (data == null) {
      throw Exception('User not found for id: $userId');
    }

    return UserModel.fromJson(data);
  }

  @override
  Future<void> updateProfile(UserEntity user) async {
    // Update only the editable name so additive fields on the
    // user document (loyaltyPoints, push tokens) survive.
    // A full set() here would wipe them.
    try {
      await databaseServices.updateData(
        path: FirebaseEndpoints.usersCollection,
        documentID: user.uId,
        data: {'name': user.name},
      );
    } catch (_) {
      // Document missing (legacy account): create it whole.
      await databaseServices.addData(
        path: FirebaseEndpoints.usersCollection,
        documentID: user.uId,
        data: UserModel.fromEntity(user).toMap(),
      );
    }
  }

  @override
  Future<void> changePassword(String newPassword) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await user.updatePassword(newPassword);
    } else {
      throw Exception('No user is currently signed in.');
    }
  }
}
