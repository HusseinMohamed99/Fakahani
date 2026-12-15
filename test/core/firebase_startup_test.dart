import 'package:fakahani/core/networking/firebase/firebase_startup.dart';
import 'package:fakahani/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
// ignore: depend_on_referenced_packages
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setupFirebaseCoreMocks();

  test('mobile apps target the current Firebase project', () {
    for (final options in [
      DefaultFirebaseOptions.android,
      DefaultFirebaseOptions.ios,
    ]) {
      expect(options.projectId, 'fakahani-63f3a');
      expect(options.messagingSenderId, '990510477669');
      expect(options.storageBucket, 'fakahani-63f3a.firebasestorage.app');
      expect(options.appId, startsWith('1:990510477669:'));
    }
    expect(DefaultFirebaseOptions.ios.iosBundleId, 'com.hsmsoftware.fakahani');
  });

  test(
    'startup reuses the registered default app without replacing its options',
    () async {
      final existing = await Firebase.initializeApp();
      final reused = await ensureDefaultFirebaseApp();

      expect(reused.name, existing.name);
      expect(reused.options, existing.options);
      expect(Firebase.apps, hasLength(1));
    },
  );
}
