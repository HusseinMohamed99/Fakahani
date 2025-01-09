import 'package:fakahani/features/auth/domain/entities/user_entity.dart';

abstract class SignupState {}

class SignupInitial extends SignupState {}

class SignupLoading extends SignupState {}

class SignupSuccess extends SignupState {
  final UserEntity userEntity;
  SignupSuccess({required this.userEntity});
}

class SignupError extends SignupState {
  final String error;
  SignupError({required this.error});
}
