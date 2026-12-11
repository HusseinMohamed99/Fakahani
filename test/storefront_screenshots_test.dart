import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

const screens = [
  'ar-home',
  'ar-categories',
  'ar-search',
  'ar-details',
  'ar-cart',
  'ar-checkout',
  'ar-profile',
  'en-home',
  'en-details',
];

void main() {
  test('landing gallery references the full set and the release APK', () {
    final html = File('docs/index.html').readAsStringSync();
    for (final screen in screens) {
      expect(html, contains('src="screenshots/$screen.png"'));
    }
    expect(html, contains('releases/download/v2.0.1/fakahani-2.0.1.apk'));
    expect(html, contains('لا توجد تقييمات بعد'));
    expect(File('docs/favicon.svg').existsSync(), isTrue);
  });

  for (final screen in screens) {
    test('$screen keeps the native Pixel capture dimensions', () {
      final file = File('docs/screenshots/$screen.png').openSync();
      addTearDown(file.closeSync);
      final header = ByteData.sublistView(file.readSync(24));
      expect(header.getUint32(0), 0x89504e47);
      expect(header.getUint32(16), 1280);
      expect(header.getUint32(20), 2856);
    });
  }
}
