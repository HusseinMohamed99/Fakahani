import 'dart:convert';

import 'package:fakahani/core/helpers/constants/keys.dart';
import 'package:fakahani/core/networking/cache/caching_helper.dart';
import 'package:fakahani/features/auth/data/models/user_model.dart';
import 'package:fakahani/features/auth/domain/entities/user_entity.dart';
import 'package:fakahani/features/profile/domain/repos/profile_repo.dart';
import 'package:fakahani/features/profile/presentation/logic/profile_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Profile basics. The backend user document only carries
/// name/email/image: name is editable here, email and photo are
/// shown read-only (changing the Auth email or uploading a photo
/// has no backend wiring), and there is no phone field.
class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(this.profileRepo) : super(ProfileInitial());

  final ProfileRepo profileRepo;

  Future<void> getUserProfile(String userId) async {
    emit(ProfileLoading());
    try {
      final user = await profileRepo.getProfile(userId);
      emit(ProfileLoaded(user));
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }

  Future<bool> updateProfile(UserEntity user) async {
    try {
      await profileRepo.updateProfile(user);
      // Keep the cached user (avatar/header/checkout) in sync.
      try {
        await CachingHelper.setData(
          SharedPrefKeys.userData,
          jsonEncode(UserModel.fromEntity(user).toMap()),
        );
      } catch (_) {
        // Cache refresh is best-effort; the save already landed.
      }
      emit(ProfileUpdated(user));
      return true;
    } catch (e) {
      emit(ProfileError(e.toString()));
      return false;
    }
  }

  Future<bool> changePassword(String password) async {
    try {
      await profileRepo.changePassword(password);
      return true;
    } catch (e) {
      emit(ProfileError(e.toString()));
      return false;
    }
  }
}
