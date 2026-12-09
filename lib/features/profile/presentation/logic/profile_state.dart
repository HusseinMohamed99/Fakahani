import 'package:fakahani/features/auth/domain/entities/user_entity.dart';

abstract class ProfileState {}

class ProfileInitial extends ProfileState {}

class ProfileLoading extends ProfileState {}

class ProfileLoaded extends ProfileState {
  ProfileLoaded(this.user);
  final UserEntity user;
}

class ProfileUpdated extends ProfileState {
  ProfileUpdated(this.user);
  final UserEntity user;
}

class ProfileError extends ProfileState {
  ProfileError(this.message);
  final String message;
}
