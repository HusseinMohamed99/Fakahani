abstract class ForgetPasswordState {}

class ForgetPasswordInitial extends ForgetPasswordState {}

class ForgetPasswordLoading extends ForgetPasswordState {}

class ForgetPasswordSuccess extends ForgetPasswordState {}

class ForgetPasswordError extends ForgetPasswordState {
  ForgetPasswordError(this.error);
  final String error;
}

class ForgetPasswordValidationFailed extends ForgetPasswordState {}
