import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:fakahani/core/helpers/constants/firebase_endpoints.dart';
import 'package:fakahani/core/helpers/constants/keys.dart';
import 'package:fakahani/core/helpers/functions/app_logs.dart';
import 'package:fakahani/core/networking/cache/caching_helper.dart';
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
  AuthRepoImpl({
    required this.firebaseAuthServices,
    required this.databaseServices,
  });
  final FirebaseAuthServices firebaseAuthServices;
  final DatabaseServices databaseServices;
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
      final userEntity = UserEntity(
        name: name,
        email: email,
        uId: user.uid,
        image:
            user.photoURL ??
            'https://wzgwqqmirorunehpxmps.supabase.co/storage/v1/object/public/fruits_images/images/image_avatr.png',
      );
      await insertUserData(user: userEntity);
      return Right(userEntity);
    } on CustomException catch (e) {
      await deleteUser(user);
      return Left(ServerFailure(e.message));
    } catch (e) {
      if (user != null) {
        await firebaseAuthServices.deleteUserAccount();
      }
      return Left(ServerFailure(authErrorMessages.generalErrorMessage!));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> signInWithEmailAndPassword(
    String email,
    String password,
    AuthErrorMessages authErrorMessages,
  ) async {
    try {
      final user = await firebaseAuthServices.signInWithEmailAndPassword(
        email: email,
        password: password,
        authErrorMessages: authErrorMessages,
      );
      final userEntity = await getUserData(userID: user.uid);
      await saveUserData(user: userEntity);
      return Right(userEntity);
    } on CustomException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(authErrorMessages.generalErrorMessage ?? ''));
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
      final userEntity = UserModel.fromFirebaseUser(user);
      await checkIfUserExists(userEntity, user);
      await saveUserData(user: userEntity);
      return Right(userEntity);
    } on CustomException catch (e) {
      await deleteUser(user);
      return Left(ServerFailure(e.message));
    } catch (e) {
      await deleteUser(user);
      AppLogs.errorLog(
        'AuthRepoImpl.signInWithGoogle Exception: ${e.toString()} ',
        'Auth',
      );
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> signInWithFacebook() async {
    User? user;
    try {
      user = await firebaseAuthServices.signInWithFacebook();
      final userEntity = UserModel.fromFirebaseUser(user);
      await checkIfUserExists(userEntity, user);
      await saveUserData(user: userEntity);
      return Right(userEntity);
    } on CustomException catch (e) {
      await deleteUser(user);
      return Left(ServerFailure(e.message));
    } catch (e) {
      await deleteUser(user);
      AppLogs.errorLog(
        'AuthRepoImpl.signInWithFacebook Exception: ${e.toString()} ',
        'Auth',
      );
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> signInWithApple() async {
    User? user;
    try {
      user = await firebaseAuthServices.signInWithApple();

      final userEntity = UserModel.fromFirebaseUser(user);
      await checkIfUserExists(userEntity, user);
      await saveUserData(user: userEntity);
      return Right(userEntity);
    } on CustomException catch (e) {
      await deleteUser(user);
      return Left(ServerFailure(e.message));
    } catch (e) {
      await deleteUser(user);
      AppLogs.errorLog(
        'AuthRepoImpl.signinWithApple Exception: ${e.toString()} ',
        'Auth',
      );
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<void> checkIfUserExists(UserModel userEntity, User user) async {
    final isUserExists = await databaseServices.checkIfDocumentExists(
      path: FirebaseEndpoints.isUserExists,
      documentID: userEntity.uId,
    );
    if (isUserExists) {
      await getUserData(userID: user.uid);
    } else {
      await insertUserData(user: userEntity);
    }
  }

  @override
  Future insertUserData({required UserEntity user}) async {
    await databaseServices.addData(
      path: FirebaseEndpoints.insertUserData,
      data: UserModel.fromEntity(user).toMap(),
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
    final userData = await databaseServices.getData(
      path: FirebaseEndpoints.getUserData,
      documentID: userID,
    );
    return UserModel.fromJson(userData);
  }

  Future<void> saveUserToken(String token) async {
    await CachingHelper.setSecuredString(SharedPrefKeys.userToken, token);
  }

  @override
  Future saveUserData({required UserEntity user}) async {
    final jsonData = jsonEncode(UserModel.fromEntity(user).toMap());
    await saveUserToken(user.uId);
    await CachingHelper.setData(SharedPrefKeys.userData, jsonData);
  }

  @override
  Future<Either<Failure, void>> forgetPassword(String email) async {
    try {
      // تحقق من تنفيذ عملية إعادة تعيين كلمة المرور
      await firebaseAuthServices.forgetPassword(email: email);
      
      return const Right(
        'تم إرسال رمز التحقق',
      ); // لأن عملية إعادة تعيين كلمة المرور لا ترجع أي قيمة
    } on CustomException catch (e) {
      return Left(ServerFailure(e.message)); // التعامل مع الأخطاء المخصصة
    } catch (e) {
      // التعامل مع الأخطاء العامة
      return Left(ServerFailure('حدث خطأ غير متوقع: $e'));
    }
  }
}
