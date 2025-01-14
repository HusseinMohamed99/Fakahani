import 'package:dartz/dartz.dart';
import 'package:fakahani/core/helpers/functions/app_logs.dart';
import 'package:fakahani/core/networking/errors/exceptions.dart';
import 'package:fakahani/core/networking/errors/failures.dart';
import 'package:fakahani/core/networking/firebase/firebase_auth_services.dart';
import 'package:fakahani/features/auth/data/models/user_model.dart';
import 'package:fakahani/features/auth/domain/entities/user_entity.dart';
import 'package:fakahani/features/auth/domain/repo/auth_repo.dart';

class AuthRepoImpl extends AuthRepo {
  final FirebaseAuthServices firebaseAuthServices;

  AuthRepoImpl({required this.firebaseAuthServices});
  @override
  Future<Either<Failure, UserEntity>> createUserWithEmailAndPassword(
    String email,
    String password,
    String name,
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
    try {
      var user = await firebaseAuthServices.createUserWithEmailAndPassword(
        email: email,
        password: password,
        weakPasswordMessage: weakPasswordMessage,
        emailAlreadyInUseMessage: emailAlreadyInUseMessage,
        generalErrorMessage: generalErrorMessage,
        internetConnectionMessage: internetConnectionMessage,
        internalErrorMessage: internalErrorMessage,
        tooManyRequestsMessage: tooManyRequestsMessage,
        userDisabledMessage: userDisabledMessage,
        operationNotAllowedMessage: operationNotAllowedMessage,
        invalidEmailMessage: invalidEmailMessage,
      );
      return Right(
        UserModel.fromFirebaseUser(user),
      );
    } on CustomException catch (e) {
      return Left(
        ServerFailure(e.message),
      );
    } catch (e) {
      return Left(
        ServerFailure(generalErrorMessage),
      );
    }
  }

  @override
  Future<Either<Failure, UserEntity>> signInWithEmailAndPassword(
    String email,
    String password,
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
    try {
      var user = await firebaseAuthServices.signInWithEmailAndPassword(
        email: email,
        password: password,
        wrongPasswordMessage: wrongPasswordMessage,
        userNotFoundMessage: userNotFoundMessage,
        generalErrorMessage: generalErrorMessage,
        internetConnectionMessage: internetConnectionMessage,
        internalErrorMessage: internalErrorMessage,
        tooManyRequestsMessage: tooManyRequestsMessage,
        userDisabledMessage: userDisabledMessage,
        operationNotAllowedMessage: operationNotAllowedMessage,
        invalidEmailMessage: invalidEmailMessage,
      );
      return Right(
        UserModel.fromFirebaseUser(user),
      );
    } on CustomException catch (e) {
      return Left(
        ServerFailure(e.message),
      );
    } catch (e) {
      return Left(
        ServerFailure(generalErrorMessage),
      );
    }
  }

  @override
  Future<Either<Failure, UserEntity>> signInWithGoogle(
    String accountExistsMessage,
    String invalidCredentialMessage,
    String internetConnectionMessage,
    String generalErrorMessage,
    String cancelByUserErrorMessage,
  ) async {
    try {
      var user = await firebaseAuthServices.signInWithGoogle(
        cancelByUserErrorMessage: cancelByUserErrorMessage,
        accountExistsMessage:
            'An account already exists with a different credential.',
        invalidCredentialMessage:
            'The Google credential is invalid or expired.',
        internetConnectionMessage:
            'Please check your internet connection and try again.',
        generalErrorMessage:
            'An error occurred while signing in with Google. Please try again later.',
      );
      return Right(
        UserModel.fromFirebaseUser(user),
      );
    } on CustomException catch (e) {
      return Left(
        ServerFailure(e.message),
      );
    } catch (e) {
      AppLogs.errorLog(
        'AuthRepoImpl.signInWithGoogle Exception: ${e.toString()} ',
        'Auth',
      );
      return Left(
        ServerFailure(e.toString()),
      );
    }
  }
}
