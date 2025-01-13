import 'package:bloc/bloc.dart';
import 'package:fakahani/features/auth/domain/repo/auth_repo.dart';
import 'package:fakahani/features/auth/presentations/logic/signup_cubit/signup_state.dart';
import 'package:flutter/material.dart';

class SignupCubit extends Cubit<SignupState> {
  SignupCubit(this.authRepo) : super(SignupInitial());
  final AuthRepo authRepo;

  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController nameController = TextEditingController();
  final formKey = GlobalKey<FormState>();
  final AutovalidateMode autovalidateMode = AutovalidateMode.disabled;
  bool termsAccepted = false;
  Future<void> createUserWithEmailAndPassword(
    String weakPasswordMessage,
    String emailAlreadyInUseMessage,
    String generalErrorMessage,
    String internetConnectionMessage,
    String internalErrorMessage,
    String tooManyRequestsMessage,
    String userDisabledMessage,
    String operationNotAllowedMessage,
    String invalidEmailMessage,
  ) async {
    emit(SignupLoading());
    final result = await authRepo.createUserWithEmailAndPassword(
      emailController.text.trim(),
      passwordController.text.trim(),
      nameController.text.trim(),
      weakPasswordMessage,
      emailAlreadyInUseMessage,
      generalErrorMessage,
      internetConnectionMessage,
      internalErrorMessage,
      tooManyRequestsMessage,
      userDisabledMessage,
      operationNotAllowedMessage,
      invalidEmailMessage,
    );
    result.fold(
      (failure) => emit(SignupError(error: failure.message)),
      (userEntity) => emit(
        SignupSuccess(userEntity: userEntity),
      ),
    );
  }
}
