import 'package:dartz/dartz.dart';
import 'package:fakahani/core/helpers/constants/firebase_endpoints.dart';
import 'package:fakahani/core/helpers/functions/app_logs.dart';
import 'package:fakahani/core/networking/errors/auth_error_messages.dart';
import 'package:fakahani/core/networking/errors/exceptions.dart';
import 'package:fakahani/core/networking/errors/failures.dart';
import 'package:fakahani/core/networking/firebase/database_service.dart';
import 'package:fakahani/core/networking/firebase/firebase_auth_services.dart';
import 'package:fakahani/features/auth/data/models/user_model.dart';
import 'package:fakahani/features/auth/domain/entities/user_entity.dart';
import 'package:fakahani/features/auth/domain/repo/auth_repo.dart';
import 'package:firebase_auth/firebase_auth.dart';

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
    AuthErrorMessages authErrorMessages,
  ) async {
    User? user;
    try {
      user = await firebaseAuthServices.createUserWithEmailAndPassword(
        email: email,
        password: password,
        authErrorMessages: authErrorMessages,
      );
      var userEntity = UserEntity(
        name: name,
        email: email,
        uId: user.uid,
      );
      await insertUserData(user: userEntity);

      return Right(userEntity);
    } on CustomException catch (e) {
      await deleteUser(user);
      return Left(
        ServerFailure(e.message),
      );
    } catch (e) {
      if (user != null) {
        await firebaseAuthServices.deleteUserAccount();
      }
      return Left(
        ServerFailure(authErrorMessages.generalErrorMessage!),
      );
    }
  }

  @override
  Future<Either<Failure, UserEntity>> signInWithEmailAndPassword(
    String email,
    String password,
    AuthErrorMessages authErrorMessages,
  ) async {
    try {
      var user = await firebaseAuthServices.signInWithEmailAndPassword(
        email: email,
        password: password,
        authErrorMessages: authErrorMessages,
      );
      var userEntity = await getUserData(userID: user.uid);
      return Right(
        userEntity,
      );
    } on CustomException catch (e) {
      return Left(
        ServerFailure(e.message),
      );
    } catch (e) {
      return Left(
        ServerFailure(authErrorMessages.generalErrorMessage ?? ""),
      );
    }
  }

  @override
  Future<Either<Failure, UserEntity>> signInWithGoogle(
    AuthErrorMessages authErrorMessages,
  ) async {
    User? user;
    try {
      user = await firebaseAuthServices.signInWithGoogle(
        authErrorMessages: authErrorMessages,
      );
      var userEntity = UserModel.fromFirebaseUser(user);
      var isUserExists = await databaseServices.checkIfDocumentExists(
        path: FirebaseEndpoints.isUserExists,
        documentID: userEntity.uId,
      );
      if (isUserExists) {
        await getUserData(userID: user.uid);
      } else {
        await insertUserData(user: userEntity);
      }
      await insertUserData(user: userEntity);
      return Right(
        userEntity,
      );
    } on CustomException catch (e) {
      await deleteUser(user);
      return Left(
        ServerFailure(e.message),
      );
    } catch (e) {
      await deleteUser(user);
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
    User? user;
    try {
      user = await firebaseAuthServices.signInWithFacebook();
      var userEntity = UserModel.fromFirebaseUser(user);
      var isUserExists = await databaseServices.checkIfDocumentExists(
        path: FirebaseEndpoints.isUserExists,
        documentID: userEntity.uId,
      );
      if (isUserExists) {
        await getUserData(userID: user.uid);
      } else {
        await insertUserData(user: userEntity);
      }
      return Right(
        userEntity,
      );
    } on CustomException catch (e) {
      await deleteUser(user);
      return Left(
        ServerFailure(e.message),
      );
    } catch (e) {
      await deleteUser(user);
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
    User? user;
    try {
      user = await firebaseAuthServices.signInWithApple();

      var userEntity = UserModel.fromFirebaseUser(user);
      var isUserExists = await databaseServices.checkIfDocumentExists(
        path: FirebaseEndpoints.isUserExists,
        documentID: userEntity.uId,
      );
      if (isUserExists) {
        await getUserData(userID: user.uid);
      } else {
        await insertUserData(user: userEntity);
      }
      return Right(
        userEntity,
      );
    } on CustomException catch (e) {
      await deleteUser(user);
      return Left(
        ServerFailure(e.message),
      );
    } catch (e) {
      await deleteUser(user);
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
      documentID: user.uId,
    );
  }

  Future<void> deleteUser(User? user) async {
    if (user != null) {
      await firebaseAuthServices.deleteUserAccount();
    }
  }

  @override
  Future<UserEntity> getUserData({required String userID}) async {
    var userData = await databaseServices.getData(
      path: FirebaseEndpoints.getUserData,
      documentID: userID,
    );
    return UserModel.fromJson(userData);
  }
}
