import 'package:fakahani/core/networking/errors/auth_error_messages.dart';
import 'package:fakahani/features/auth/domain/repo/auth_repo.dart';
import 'package:fakahani/features/auth/presentation/forget_password/presentation/logic/forget_password_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ForgetPasswordCubit extends Cubit<ForgetPasswordState> {
  ForgetPasswordCubit(this.authRepo) : super(ForgetPasswordInitial());
  final AuthRepo authRepo;

  TextEditingController emailController = TextEditingController();
  final formKey = GlobalKey<FormState>();
  AutovalidateMode autovalidateMode = AutovalidateMode.disabled;

  Future<void> sendResetPasswordEmail(
  ) async {
    if (!formKey.currentState!.validate()) {
      autovalidateMode = AutovalidateMode.always;
      emit(ForgetPasswordValidationFailed());
      return;
    }

    emit(ForgetPasswordLoading());

    final result = await authRepo.forgetPassword(
      emailController.text,
    );
    print(emailController.text);

    result.fold(
      (failure) => emit(ForgetPasswordError(failure.message)),
      (_) => emit(ForgetPasswordSuccess()),
    );
  }
}
