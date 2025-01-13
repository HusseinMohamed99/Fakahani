import 'package:dartz/dartz.dart';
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
  ) async {
    try {
      var user = await firebaseAuthServices.createUserWithEmailAndPassword(
        email: email,
        password: password,
        weakPasswordMessage: weakPasswordMessage,
        emailAlreadyInUseMessage: emailAlreadyInUseMessage,
        generalErrorMessage: generalErrorMessage,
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
}
