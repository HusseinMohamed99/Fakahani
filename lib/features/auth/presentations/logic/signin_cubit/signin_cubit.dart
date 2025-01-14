import 'package:fakahani/features/auth/domain/repo/auth_repo.dart';
import 'package:fakahani/features/auth/presentations/logic/signin_cubit/signin_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SigninCubit extends Cubit<SigninState> {
  SigninCubit(this.authRepo) : super(SigninInitial());
  final AuthRepo authRepo;

  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  final formKey = GlobalKey<FormState>();
  AutovalidateMode autovalidateMode = AutovalidateMode.disabled;

  Future<void> signInWithEmailAndPassword(
    String wrongPasswordMessage,
    String userNotFoundMessage,
    String generalErrorMessage,
    String internetConnectionMessage,
    String internalErrorMessage,
    String tooManyRequestsMessage,
    String userDisabledMessage,
    String operationNotAllowedMessage,
    String invalidEmailMessage,
  ) async {
    emit(SigninLoading());
    final result = await authRepo.signInWithEmailAndPassword(
      emailController.text.trim(),
      passwordController.text.trim(),
      wrongPasswordMessage,
      userNotFoundMessage,
      generalErrorMessage,
      internetConnectionMessage,
      internalErrorMessage,
      tooManyRequestsMessage,
      userDisabledMessage,
      operationNotAllowedMessage,
      invalidEmailMessage,
    );
    result.fold(
      (failure) => emit(SigninError(error: failure.message)),
      (userEntity) => emit(SigninSuccess(userEntity: userEntity)),
    );
  }

  Future<void> signInWithGoogle(
    String accountExistsMessage,
    String invalidCredentialMessage,
    String internetConnectionMessage,
    String generalErrorMessage,
    String cancelByUserMessage,
    String userDisabledMessage,
    String operationNotAllowedMessage,
  ) async {
    emit(SigninLoading());
    final result = await authRepo.signInWithGoogle(
      cancelByUserMessage,
      accountExistsMessage,
      invalidCredentialMessage,
      internetConnectionMessage,
      generalErrorMessage,
      userDisabledMessage,
      operationNotAllowedMessage,
    );
    result.fold(
      (failure) => emit(SigninError(error: failure.message)),
      (userEntity) => emit(SigninSuccess(userEntity: userEntity)),
    );
  }

  Future<void> signInWithFacebook() async {
    emit(SigninLoading());
    final result = await authRepo.signInWithFacebook();
    result.fold(
      (failure) => emit(SigninError(error: failure.message)),
      (userEntity) => emit(SigninSuccess(userEntity: userEntity)),
    );
  }

  Future<void> signInWithApple() async {
    emit(SigninLoading());
    final result = await authRepo.signInWithApple();
    result.fold(
      (failure) => emit(SigninError(error: failure.message)),
      (userEntity) => emit(SigninSuccess(userEntity: userEntity)),
    );
  }
}
