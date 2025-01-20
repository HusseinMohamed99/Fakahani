import 'package:fakahani/features/auth/domain/entities/user_entity.dart';

abstract class SignupState {}

class SignupInitial extends SignupState {}

class SignupLoading extends SignupState {}

class SignupSuccess extends SignupState {
  SignupSuccess({required this.userEntity});
  final UserEntity userEntity;
}

class SignupError extends SignupState {
  SignupError({required this.error});
  final String error;
}
