import 'package:fakahani/core/helpers/functions/app_logs.dart';
import 'package:fakahani/core/networking/errors/exceptions.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseAuthServices {
  Future<User> createUserWithEmailAndPassword({
    required String email,
    required String password,
    required String weakPasswordMessage,
    required String emailAlreadyInUseMessage,
    required String generalErrorMessage,
  }) async {
    try {
      final credential =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential.user!;
    } on FirebaseAuthException catch (e) {
      AppLogs.errorLog('FirebaseAuthException: ${e.code}', 'Auth');

      if (e.code == 'weak-password') {
        AppLogs.errorLog(weakPasswordMessage, 'Auth');
        throw CustomException(message: weakPasswordMessage);
      } else if (e.code == 'email-already-in-use') {
        AppLogs.errorLog(emailAlreadyInUseMessage, 'Auth');
        throw CustomException(message: emailAlreadyInUseMessage);
      } else {
        AppLogs.errorLog(generalErrorMessage, 'Auth');
        throw CustomException(message: generalErrorMessage);
      }
    } catch (e) {
      AppLogs.errorLog('Unexpected error: $e', 'Auth');
      throw CustomException(message: generalErrorMessage);
    }
  }
}
