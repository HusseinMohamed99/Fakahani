import 'package:fakahani/features/profile/data/repos/profile_repo_impl.dart';
import 'package:fakahani/features/profile/presentation/logic/profile_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProfileCubit extends Cubit<ProfileState> {

  ProfileCubit(this.repo) : super(ProfileInitial());
  final ProfileRepoImpl repo;

  void loadProfile() async {
    emit(ProfileLoading());
    try {
      final user = await repo.getProfile();
      emit(ProfileLoaded(user));
    } catch (e) {
      emit(ProfileError('Failed to load profile'));
    }
  }

  void updateProfile(String name) async {
    emit(ProfileUpdating());
    await repo.updateProfile(name: name);
    loadProfile();
  }

  void changePassword(String oldPassword, String newPassword) async {
    emit(ProfileChangingPassword());
    await repo.changePassword(
      oldPassword: oldPassword,
      newPassword: newPassword,
    );
    emit(ProfilePasswordChanged());
  }
}
