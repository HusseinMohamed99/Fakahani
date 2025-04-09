import 'package:fakahani/features/profile/domain/entities/user_entity.dart';

abstract class ProfileState {}

class ProfileInitial extends ProfileState {}

class ProfileLoading extends ProfileState {}

class ProfileLoaded extends ProfileState {
  final UserEntity user;
  ProfileLoaded(this.user);
}

class ProfileUpdating extends ProfileState {}

class ProfileChangingPassword extends ProfileState {}

class ProfilePasswordChanged extends ProfileState {}

class ProfileError extends ProfileState {
  final String message;
  ProfileError(this.message);
}