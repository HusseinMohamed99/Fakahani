import 'package:dartz/dartz.dart';
import 'package:fakahani/core/networking/errors/failures.dart';
import 'package:fakahani/features/auth/domain/entities/user_entity.dart';

abstract class AuthRepo {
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
  );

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
  );
  Future<Either<Failure, UserEntity>> signInWithGoogle(
    String accountExistsMessage,
    String invalidCredentialMessage,
    String internetConnectionMessage,
    String generalErrorMessage,
    String cancelByUserMessage,
    String userDisabledMessage,
    String operationNotAllowedMessage,
  );
  Future<Either<Failure, UserEntity>> signInWithFacebook();

  Future<Either<Failure, UserEntity>> signInWithApple();

  Future insertUserData({required UserEntity user});
}
