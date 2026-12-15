import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:fakahani/core/helpers/functions/app_logs.dart';
import 'package:fakahani/core/networking/errors/auth_error_messages.dart';
import 'package:fakahani/core/networking/errors/exceptions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

class FirebaseAuthServices {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  static bool _isGoogleSignInInProgress = false;

  Future<User> createUserWithEmailAndPassword({
    required String email,
    required String password,
    required AuthErrorMessages authErrorMessages,
  }) async {
    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential.user!;
    } on FirebaseAuthException catch (e) {
      AppLogs.errorLog(
        'FirebaseAuthServices.createUserWithEmailAndPassword'
            ' Exception: ${e.toString()} "Error code: ${e.code}"',
        'Auth',
      );
      if (e.code == 'weak-password') {
        AppLogs.errorLog(authErrorMessages.weakPasswordMessage ?? '', 'Auth');
        throw CustomException(
          message: authErrorMessages.weakPasswordMessage ?? '',
        );
      } else if (e.code == 'email-already-in-use') {
        AppLogs.errorLog(
          authErrorMessages.emailAlreadyInUseMessage ?? '',
          'Auth',
        );
        throw CustomException(
          message: authErrorMessages.emailAlreadyInUseMessage ?? '',
        );
      } else if (e.code == 'invalid-email') {
        throw CustomException(
          message: authErrorMessages.invalidEmailMessage ?? '',
        );
      } else if (e.code == 'operation-not-allowed') {
        throw CustomException(
          message: authErrorMessages.operationNotAllowedMessage ?? '',
        );
      } else if (e.code == 'user-disabled') {
        throw CustomException(
          message: authErrorMessages.userDisabledMessage ?? '',
        );
      } else if (e.code == 'network-request-failed') {
        AppLogs.errorLog(
          authErrorMessages.internetConnectionMessage ?? '',
          'Auth',
        );
        throw CustomException(
          message: authErrorMessages.internetConnectionMessage ?? '',
        );
      } else if (e.code == 'internal-error') {
        throw CustomException(
          message: authErrorMessages.internalErrorMessage ?? '',
        );
      } else if (e.code == 'too-many-requests') {
        throw CustomException(
          message: authErrorMessages.tooManyRequestsMessage ?? '',
        );
      } else {
        AppLogs.errorLog(authErrorMessages.generalErrorMessage ?? '', 'Auth');
        throw CustomException(
          message: authErrorMessages.generalErrorMessage ?? '',
        );
      }
    } catch (e) {
      AppLogs.errorLog(
        'FirebaseAuthServices.createUserWithEmailAndPassword'
            'Exception:: ${e.toString()}',
        'Auth',
      );
      throw CustomException(
        message: authErrorMessages.generalErrorMessage ?? '',
      );
    }
  }

  Future<User> signInWithEmailAndPassword({
    required String email,
    required String password,
    required AuthErrorMessages authErrorMessages,
  }) async {
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential.user!;
    } on FirebaseAuthException catch (e) {
      AppLogs.errorLog(
        'FirebaseAuthServices.signInWithEmailAndPassword '
            'Exception: ${e.toString()} "Error code: ${e.code}"',
        'Auth',
      );
      if (e.code == 'wrong-password') {
        AppLogs.errorLog(authErrorMessages.userNotFoundMessage ?? '', 'Auth');
        throw CustomException(
          message: authErrorMessages.userNotFoundMessage ?? '',
        );
      } else if (e.code == 'user-not-found') {
        AppLogs.errorLog(authErrorMessages.userNotFoundMessage ?? '', 'Auth');
        throw CustomException(
          message: authErrorMessages.userNotFoundMessage ?? '',
        );
      } else if (e.code == 'network-request-failed') {
        AppLogs.errorLog(
          authErrorMessages.internetConnectionMessage ?? '',
          'Auth',
        );
        throw CustomException(
          message: authErrorMessages.internetConnectionMessage ?? '',
        );
      } else if (e.code == 'internal-error') {
        throw CustomException(
          message: authErrorMessages.internalErrorMessage ?? '',
        );
      } else if (e.code == 'too-many-requests') {
        throw CustomException(
          message: authErrorMessages.tooManyRequestsMessage ?? '',
        );
      } else if (e.code == 'user-disabled') {
        throw CustomException(
          message: authErrorMessages.userDisabledMessage ?? '',
        );
      } else if (e.code == 'operation-not-allowed') {
        throw CustomException(
          message: authErrorMessages.operationNotAllowedMessage ?? '',
        );
      } else if (e.code == 'invalid-email') {
        throw CustomException(
          message: authErrorMessages.invalidEmailMessage ?? '',
        );
      } else if (e.code == 'invalid-credential') {
        throw CustomException(
          message: authErrorMessages.userNotFoundMessage ?? '',
        );
      } else {
        AppLogs.errorLog(authErrorMessages.generalErrorMessage ?? '', 'Auth');
        throw CustomException(
          message: authErrorMessages.generalErrorMessage ?? '',
        );
      }
    } catch (e) {
      AppLogs.errorLog(
        'FirebaseAuthServices.signInWithEmailAndPassword'
            'Exception: ${e.toString()} ',
        'Auth',
      );
      throw CustomException(
        message: authErrorMessages.generalErrorMessage ?? '',
      );
    }
  }

  Future<User> signInWithGoogle({
    required AuthErrorMessages authErrorMessages,
  }) async {
    // حارس ضد الضغط المزدوج
    if (_isGoogleSignInInProgress) {
      AppLogs.infoLog('GSIGN: already signing in, skipping', 'Auth');
      throw CustomException(
        message: authErrorMessages.generalErrorMessage ?? '',
      );
    }
    _isGoogleSignInInProgress = true;

    try {
      final signIn = GoogleSignIn.instance;
      AppLogs.infoLog(
        'GSIGN: supports=${signIn.supportsAuthenticate()}',
        'Auth',
      );

      if (!signIn.supportsAuthenticate()) {
        throw CustomException(
          message: 'تسجيل Google غير مدعوم على هذه المنصة.',
        );
      }

      final account = await signIn.authenticate();
      AppLogs.infoLog('GSIGN: got account id=${account.id}', 'Auth');

      final idToken = account.authentication.idToken;
      if (idToken == null) {
        throw CustomException(
          message:
              authErrorMessages.generalErrorMessage ??
              'فشل الحصول على idToken من Google.',
        );
      }

      final credential = GoogleAuthProvider.credential(idToken: idToken);
      return (await _firebaseAuth.signInWithCredential(credential)).user!;
    } on GoogleSignInException catch (e) {
      // لو تم الإلغاء من النظام أو المستخدم
      if (e.code == GoogleSignInExceptionCode.canceled) {
        AppLogs.infoLog('GSIGN: sign-in canceled', 'Auth');
        // هنا ممكن ترجع null أو تعمل throw استثناء مخصص يتعامل معاه Cubit
        throw CustomException(message: 'تم إلغاء العملية');
      } else {
        AppLogs.errorLog('GSIGN: failed code=${e.code.name}', 'Auth');
        throw CustomException(
          message: authErrorMessages.generalErrorMessage ?? 'فشل تسجيل Google',
        );
      }
    } on FirebaseAuthException catch (e) {
      AppLogs.errorLog(
        'FirebaseAuthServices.signInWithGoogle FirebaseAuthException: '
            '${e.code}',
        'Auth',
      );
      if (e.code == 'account-exists-with-different-credential') {
        throw CustomException(
          message: authErrorMessages.accountExistsMessage ?? '',
        );
      } else if (e.code == 'invalid-credential') {
        throw CustomException(
          message: authErrorMessages.invalidCredentialMessage ?? '',
        );
      } else if (e.code == 'network-request-failed') {
        throw CustomException(
          message: authErrorMessages.internetConnectionMessage ?? '',
        );
      } else if (e.code == 'user-disabled') {
        throw CustomException(
          message: authErrorMessages.userDisabledMessage ?? '',
        );
      } else if (e.code == 'operation-not-allowed') {
        throw CustomException(
          message: authErrorMessages.operationNotAllowedMessage ?? '',
        );
      } else {
        throw CustomException(
          message: authErrorMessages.generalErrorMessage ?? '',
        );
      }
    } catch (e) {
      AppLogs.errorLog(
        'FirebaseAuthServices.signInWithGoogle Exception: ${e.toString()}',
        'Auth',
      );
      throw CustomException(
        message: authErrorMessages.generalErrorMessage ?? '',
      );
    } finally {
      _isGoogleSignInInProgress = false;
    }
  }

  Future<User> signInWithFacebook() async {
    // Trigger the sign-in flow
    final LoginResult loginResult = await FacebookAuth.instance.login();

    // Create a credential from the access token
    final OAuthCredential facebookAuthCredential =
        FacebookAuthProvider.credential(loginResult.accessToken!.tokenString);

    // Once signed in, return the UserCredential
    return (await _firebaseAuth.signInWithCredential(
      facebookAuthCredential,
    )).user!;
  }

  /// Generates a cryptographically secure random nonce, to be included in a
  /// credential request.
  String generateNonce([int length = 32]) {
    const charset =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(
      length,
      (_) => charset[random.nextInt(charset.length)],
    ).join();
  }

  /// Returns the sha256 hash of [input] in hex notation.
  String sha256ofString(String input) {
    final bytes = utf8.encode(input);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  Future<User> signInWithApple() async {
    // To prevent replay attacks with the credential returned from Apple, we
    // include a nonce in the credential request. When signing in with
    // Firebase, the nonce in the id token returned by Apple, is expected to
    // match the sha256 hash of `rawNonce`.
    final rawNonce = generateNonce();
    final nonce = sha256ofString(rawNonce);

    // Request credential for the currently signed in Apple account.
    final appleCredential = await SignInWithApple.getAppleIDCredential(
      scopes: [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ],
      nonce: nonce,
    );

    // Create an `OAuthCredential` from the credential returned by Apple.
    final oauthCredential = OAuthProvider(
      'apple.com',
    ).credential(idToken: appleCredential.identityToken, rawNonce: rawNonce);

    // Sign in the user with Firebase. If the nonce we generated earlier does
    // not match the nonce in `appleCredential.identityToken`,
    // sign in will fail.
    return (await _firebaseAuth.signInWithCredential(oauthCredential)).user!;
  }

  /// The signed-in uid, or null when signed out.
  String? get currentUserId => _firebaseAuth.currentUser?.uid;

  String? get currentUserEmail => _firebaseAuth.currentUser?.email;

  /// Firebase requires a recent sign-in for account
  /// deletion. True when the last sign-in is older than
  /// five minutes (or unknown), so callers can ask for
  /// the password BEFORE deleting any Firestore data.
  bool get authNeedsRecentLogin {
    final last = _firebaseAuth.currentUser?.metadata.lastSignInTime;
    if (last == null) return true;
    return DateTime.now().difference(last) > const Duration(minutes: 5);
  }

  Future<void> reauthenticateWithPassword(String password) async {
    final user = _firebaseAuth.currentUser;
    final email = user?.email;
    if (user == null || email == null) {
      throw StateError('no-signed-in-user');
    }
    await user.reauthenticateWithCredential(
      EmailAuthProvider.credential(email: email, password: password),
    );
  }

  Future deleteUserAccount() async {
    final user = _firebaseAuth.currentUser;
    if (user == null) {
      throw StateError('no-signed-in-user');
    }
    // May throw requires-recent-login; callers surface that
    // honestly and ask the user to sign in again and retry.
    await user.delete();
  }

  bool isLoggedIn() {
    return _firebaseAuth.currentUser != null;
  }

  Future logout() async {
    await _firebaseAuth.signOut();
  }

  Future<void> forgetPassword({required String email}) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
    } catch (e) {
      // تسجيل التفاصيل بشكل أكبر
      AppLogs.errorLog(
        'FirebaseAuthServices.forgetPassword Exception: ${e.toString()}',
        '',
      );
      if (e is FirebaseAuthException) {
        // معالجة الأخطاء المخصصة من FirebaseAuth
        if (e.code == 'user-not-found') {
          throw CustomException(message: 'البريد الإلكتروني غير مسجل');
        } else if (e.code == 'invalid-email') {
          throw CustomException(message: 'البريد الإلكتروني غير صالح');
        }
      }
      // رفع الاستثناء في حالة أخرى
      throw CustomException(
        message: 'حدث خطأ أثناء محاولة إعادة تعيين كلمة المرور',
      );
    }
  }
}
