import 'package:fakahani/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';

Future<FirebaseApp> ensureDefaultFirebaseApp() async {
  if (Firebase.apps.isEmpty) {
    return Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }
  return Firebase.app();
}
