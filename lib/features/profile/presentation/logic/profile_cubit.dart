import 'package:fakahani/features/auth/domain/entities/user_entity.dart';
import 'package:fakahani/features/profile/domain/repos/profile_repo.dart';
import 'package:fakahani/features/profile/presentation/logic/profile_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// profile_cubit.dart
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

 
  Future<void> updateProfile(UserEntity user) async {
    emit(ProfileLoading());
    try {
      await profileRepo.updateProfile(user);
      emit(ProfileUpdated());
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }

  Future<void> changePassword(String password) async {
    try {
      await profileRepo.changePassword(password);
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }
}
