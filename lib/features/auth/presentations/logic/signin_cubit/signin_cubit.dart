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
  final AutovalidateMode autovalidateMode = AutovalidateMode.disabled;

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
}
