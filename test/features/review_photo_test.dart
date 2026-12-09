import 'dart:typed_data';

import 'package:fakahani/features/review/data/review_photo.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('review photo encoding', () {
    test('round-trips small photos as data URIs', () {
      final bytes = Uint8List.fromList([1, 2, 3, 4, 5]);
      final encoded = encodeReviewPhoto(bytes);
      expect(encoded, isNotNull);
      expect(isReviewPhotoDataUri(encoded), isTrue);
      expect(decodeReviewPhoto(encoded), bytes);
    });

    test('rejects empty and oversized photos', () {
      expect(encodeReviewPhoto(Uint8List(0)), isNull);
      expect(
        encodeReviewPhoto(Uint8List(maxReviewPhotoBytes + 1)),
        isNull,
      );
      expect(
        encodeReviewPhoto(Uint8List(maxReviewPhotoBytes)),
        isNotNull,
      );
    });

    test('network URLs and junk are not data URIs', () {
      expect(isReviewPhotoDataUri('https://example.com/a.jpg'), isFalse);
      expect(decodeReviewPhoto('https://example.com/a.jpg'), isNull);
      expect(decodeReviewPhoto('data:image/jpeg;base64,!!!'), isNull);
      expect(decodeReviewPhoto(null), isNull);
    });
  });
}
