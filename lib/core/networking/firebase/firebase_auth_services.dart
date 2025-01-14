import 'package:fakahani/core/helpers/functions/app_logs.dart';
import 'package:fakahani/core/networking/errors/exceptions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class FirebaseAuthServices {
  Future<User> createUserWithEmailAndPassword({
    required String email,
    required String password,
    required String weakPasswordMessage,
    required String emailAlreadyInUseMessage,
    required String generalErrorMessage,
    required String internetConnectionMessage,
    required String internalErrorMessage,
    required String tooManyRequestsMessage,
    required String userDisabledMessage,
    required String operationNotAllowedMessage,
    required String invalidEmailMessage,
  }) async {
    try {
      final credential =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential.user!;
    } on FirebaseAuthException catch (e) {
      AppLogs.errorLog(
        'FirebaseAuthServices.createUserWithEmailAndPassword Exception: ${e.toString()} "Error code: ${e.code}"',
        'Auth',
      );
      if (e.code == 'weak-password') {
        AppLogs.errorLog(weakPasswordMessage, 'Auth');
        throw CustomException(message: weakPasswordMessage);
      } else if (e.code == 'email-already-in-use') {
        AppLogs.errorLog(emailAlreadyInUseMessage, 'Auth');
        throw CustomException(message: emailAlreadyInUseMessage);
      } else if (e.code == 'invalid-email') {
        throw CustomException(message: invalidEmailMessage);
      } else if (e.code == 'operation-not-allowed') {
        throw CustomException(message: operationNotAllowedMessage);
      } else if (e.code == 'user-disabled') {
        throw CustomException(message: userDisabledMessage);
      } else if (e.code == 'network-request-failed') {
        AppLogs.errorLog(internetConnectionMessage, 'Auth');
        throw CustomException(message: internetConnectionMessage);
      } else if (e.code == 'internal-error') {
        throw CustomException(message: internalErrorMessage);
      } else if (e.code == 'too-many-requests') {
        throw CustomException(message: tooManyRequestsMessage);
      } else {
        AppLogs.errorLog(generalErrorMessage, 'Auth');
        throw CustomException(message: generalErrorMessage);
      }
    } catch (e) {
      AppLogs.errorLog(
        'FirebaseAuthServices.createUserWithEmailAndPassword Exception:: ${e.toString()}',
        'Auth',
      );
      throw CustomException(message: generalErrorMessage);
    }
  }

  Future<User> signInWithEmailAndPassword({
    required String email,
    required String password,
    required String wrongPasswordMessage,
    required String userNotFoundMessage,
    required String generalErrorMessage,
    required String internetConnectionMessage,
    required String internalErrorMessage,
    required String tooManyRequestsMessage,
    required String userDisabledMessage,
    required String operationNotAllowedMessage,
    required String invalidEmailMessage,
  }) async {
    try {
      final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential.user!;
    } on FirebaseAuthException catch (e) {
      AppLogs.errorLog(
        'FirebaseAuthServices.signInWithEmailAndPassword Exception: ${e.toString()} "Error code: ${e.code}"',
        'Auth',
      );
      if (e.code == 'wrong-password') {
        AppLogs.errorLog(wrongPasswordMessage, 'Auth');
        throw CustomException(message: wrongPasswordMessage);
      } else if (e.code == 'user-not-found') {
        AppLogs.errorLog(userNotFoundMessage, 'Auth');
        throw CustomException(message: userNotFoundMessage);
      } else if (e.code == 'network-request-failed') {
        AppLogs.errorLog(internetConnectionMessage, 'Auth');
        throw CustomException(message: internetConnectionMessage);
      } else if (e.code == 'internal-error') {
        throw CustomException(message: internalErrorMessage);
      } else if (e.code == 'too-many-requests') {
        throw CustomException(message: tooManyRequestsMessage);
      } else if (e.code == 'user-disabled') {
        throw CustomException(message: userDisabledMessage);
      } else if (e.code == 'operation-not-allowed') {
        throw CustomException(message: operationNotAllowedMessage);
      } else if (e.code == 'invalid-email') {
        throw CustomException(message: invalidEmailMessage);
      } else {
        AppLogs.errorLog(generalErrorMessage, 'Auth');
        throw CustomException(message: generalErrorMessage);
      }
    } catch (e) {
      AppLogs.errorLog(
          'FirebaseAuthServices.signInWithEmailAndPassword Exception: ${e.toString()} ',
          'Auth');
      throw CustomException(message: generalErrorMessage);
    }
  }

  Future<User> signInWithGoogle({
    required String accountExistsMessage,
    required String invalidCredentialMessage,
    required String internetConnectionMessage,
    required String generalErrorMessage,
    required String cancelByUserErrorMessage,
  }) async {
    try {
      // Trigger the Google Sign-In flow
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();

      if (googleUser == null) {
        // User canceled the Google Sign-In process
        AppLogs.errorLog('Google Sign-In canceled by user.', 'Auth');
        throw CustomException(message: cancelByUserErrorMessage);
      }

      // Obtain Google Sign-In authentication details
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      if (googleAuth.accessToken == null || googleAuth.idToken == null) {
        AppLogs.errorLog(
            'Failed to retrieve Google authentication tokens.', 'Auth');
        throw CustomException(message: generalErrorMessage);
      }

      // Create a new Firebase credential using Google credentials
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in with Firebase
      final UserCredential userCredential =
          await FirebaseAuth.instance.signInWithCredential(credential);

      return userCredential.user!;
    } on FirebaseAuthException catch (e) {
      AppLogs.errorLog(
        'FirebaseAuthServices.signInWithGoogle Exception: ${e.toString()} "Error code: ${e.code}"',
        'Auth',
      );

      if (e.code == 'account-exists-with-different-credential') {
        AppLogs.errorLog(accountExistsMessage, 'Auth');
        throw CustomException(message: accountExistsMessage);
      } else if (e.code == 'invalid-credential') {
        AppLogs.errorLog(invalidCredentialMessage, 'Auth');
        throw CustomException(message: invalidCredentialMessage);
      } else if (e.code == 'network-request-failed') {
        AppLogs.errorLog(internetConnectionMessage, 'Auth');
        throw CustomException(message: internetConnectionMessage);
      } else {
        AppLogs.errorLog(generalErrorMessage, 'Auth');
        throw CustomException(message: generalErrorMessage);
      }
    } catch (e) {
      AppLogs.errorLog(
          'FirebaseAuthServices.signInWithGoogle Exception: ${e.toString()}',
          'Auth');
      throw CustomException(message: generalErrorMessage);
    }
  }
}
