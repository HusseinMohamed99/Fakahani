import 'package:dartz/dartz.dart';
import 'package:fakahani/core/helpers/constants/firebase_endpoints.dart';
import 'package:fakahani/core/helpers/functions/app_logs.dart';
import 'package:fakahani/core/networking/errors/exceptions.dart';
import 'package:fakahani/core/networking/errors/failures.dart';
import 'package:fakahani/core/networking/firebase/database_service.dart';
import 'package:fakahani/core/networking/firebase/firebase_auth_services.dart';
import 'package:fakahani/features/auth/data/models/user_model.dart';
import 'package:fakahani/features/auth/domain/entities/user_entity.dart';
import 'package:fakahani/features/auth/domain/repo/auth_repo.dart';

class AuthRepoImpl extends AuthRepo {
  final FirebaseAuthServices firebaseAuthServices;
  final DatabaseServices databaseServices;

  AuthRepoImpl({
    required this.firebaseAuthServices,
    required this.databaseServices,
  });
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
      var userEntity = UserModel.fromFirebaseUser(user);
      await insertUserData(user: userEntity);

      return Right(userEntity);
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
    String cancelByUserMessage,
    String userDisabledMessage,
    String operationNotAllowedMessage,
  ) async {
    try {
      var user = await firebaseAuthServices.signInWithGoogle(
        userDisabledMessage: userDisabledMessage,
        cancelByUserErrorMessage: cancelByUserMessage,
        accountExistsMessage: accountExistsMessage,
        invalidCredentialMessage: invalidCredentialMessage,
        internetConnectionMessage: internetConnectionMessage,
        generalErrorMessage: generalErrorMessage,
        operationNotAllowedMessage: operationNotAllowedMessage,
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

  @override
  Future<Either<Failure, UserEntity>> signInWithFacebook() async {
    try {
      var user = await firebaseAuthServices.signInWithFacebook();
      return Right(
        UserModel.fromFirebaseUser(user),
      );
    } on CustomException catch (e) {
      return Left(
        ServerFailure(e.message),
      );
    } catch (e) {
      AppLogs.errorLog(
        'AuthRepoImpl.signInWithFacebook Exception: ${e.toString()} ',
        'Auth',
      );
      return Left(
        ServerFailure(e.toString()),
      );
    }
  }

  @override
  Future<Either<Failure, UserEntity>> signInWithApple() async {
    try {
      var user = await firebaseAuthServices.signInWithApple();
      return Right(
        UserModel.fromFirebaseUser(user),
      );
    } on CustomException catch (e) {
      return Left(
        ServerFailure(e.message),
      );
    } catch (e) {
      AppLogs.errorLog(
        'AuthRepoImpl.signinWithApple Exception: ${e.toString()} ',
        'Auth',
      );
      return Left(
        ServerFailure(e.toString()),
      );
    }
  }

  @override
  Future insertUserData({required UserEntity user}) async {
    await databaseServices.addData(
      path: FirebaseEndpoints.insertUserData,
      data: user.toMap(),
    );
  }
}
