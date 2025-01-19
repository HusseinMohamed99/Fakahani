import 'package:bloc/bloc.dart';
import 'package:fakahani/core/networking/errors/auth_error_messages.dart';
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
  AutovalidateMode autovalidateMode = AutovalidateMode.disabled;
  bool termsAccepted = false;
  Future<void> createUserWithEmailAndPassword(
    AuthErrorMessages authErrorMessages,
  ) async {
    emit(SignupLoading());
    final result = await authRepo.createUserWithEmailAndPassword(
      emailController.text.trim(),
      passwordController.text.trim(),
      nameController.text.trim(),
      authErrorMessages,
    );
    result.fold(
      (failure) => emit(SignupError(error: failure.message)),
      (userEntity) => emit(
        SignupSuccess(userEntity: userEntity),
      ),
    );
  }
}
