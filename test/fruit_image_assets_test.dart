import 'dart:io';

import 'package:fakahani/core/widgets/fruit_image_assets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FruitImageAssets', () {
    test('all 24 seeded products map to bundled transparent assets', () {
      for (var i = 1; i <= 24; i++) {
        final code = 'FAK-${i.toString().padLeft(3, '0')}';
        final asset = FruitImageAssets.forCode(code);
        expect(asset, isNotNull, reason: code);
        expect(File(asset!).existsSync(), isTrue, reason: asset);
        expect(asset.endsWith('.webp'), isTrue);
      }
    });

    test('known catalog URL resolves, unknown keeps network fallback', () {
      expect(
        FruitImageAssets.forUrl(
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/'
          'c/ce/Bowl_of_Strawberries.jpg/960px-Bowl_of_Strawberries.jpg',
        ),
        'assets/images/fruit/fak-004.webp',
      );
      expect(FruitImageAssets.forUrl('https://example.com/new.jpg'), isNull);
      expect(FruitImageAssets.forCode('FAK-999'), isNull);
    });

    test('every category has a transparent tile asset', () {
      for (final category in [
        'citrus',
        'berries',
        'stone-fruit',
        'tropical',
        'melons',
        'grapes',
        'apples-pears',
        'dried-fruit',
      ]) {
        final asset = FruitImageAssets.forCategory(category);
        expect(asset, isNotNull, reason: category);
        expect(File(asset!).existsSync(), isTrue, reason: asset);
      }
    });
  });
}
