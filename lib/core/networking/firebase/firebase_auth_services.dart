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
      if (e.code == 'weak-password') {
        throw CustomException(message: weakPasswordMessage);
      } else if (e.code == 'email-already-in-use') {
        throw CustomException(message: emailAlreadyInUseMessage);
      } else {
        throw CustomException(message: generalErrorMessage);
      }
    } catch (e) {
      throw CustomException(message: generalErrorMessage);
    }
  }
}
