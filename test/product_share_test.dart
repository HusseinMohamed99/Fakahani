import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/share/product_share.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ProductLinks (goal: shared link opens the product)', () {
    test('deep link round-trips through the parser', () {
      expect(
        ProductLinks.productCodeFrom(ProductLinks.deepLink('FAK-004')),
        'FAK-004',
      );
    });

    test('parses path and https forms', () {
      expect(ProductLinks.productCodeFrom('/product/FAK-001'), 'FAK-001');
      expect(
        ProductLinks.productCodeFrom(
          'https://husseinmohamed99.github.io/Fakahani/product/FAK-002',
        ),
        'FAK-002',
      );
    });

    test('non-product routes are not deep links', () {
      expect(ProductLinks.productCodeFrom('/mainView'), isNull);
      expect(ProductLinks.productCodeFrom(null), isNull);
      expect(ProductLinks.productCodeFrom(''), isNull);
    });
  });

  group('ProductShare text (goal: share carries name, price, link)', () {
    const product = ProductEntity(
      name: 'Strawberry',
      nameAr: 'فراولة',
      nameEn: 'Strawberry',
      id: 'doc1',
      code: 'FAK-004',
      description: '',
      price: 80,
      expiryMonth: 0,
      numberOfCalories: 0,
      uintAmount: 1,
      isFeaturedItem: false,
      reviews: [],
    );

    test('arabic text has name, price and both links', () {
      final text = ProductShare.shareText(product, isArabic: true);
      expect(text, contains('فراولة'));
      expect(text, contains('80'));
      expect(text, contains('fakahani://product/FAK-004'));
      expect(text, contains('husseinmohamed99.github.io/Fakahani'));
    });

    test('english text has name, price and deep link', () {
      final text = ProductShare.shareText(product, isArabic: false);
      expect(text, contains('Strawberry'));
      expect(text, contains('80 EGP'));
      expect(text, contains('fakahani://product/FAK-004'));
    });
  });
}
