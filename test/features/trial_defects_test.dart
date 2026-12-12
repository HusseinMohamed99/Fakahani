import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/helpers/validations/validation_manager.dart';
import 'package:fakahani/features/admin/presentation/views/widgets/admin_dashboard_tab.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Egyptian mobile validation', () {
    test('accepts 010/011/012/015 with 11 digits', () {
      for (final prefix in ['010', '011', '012', '015']) {
        expect(
          ValidationManager.isValidEgyptianMobile('${prefix}12345678'),
          isTrue,
          reason: prefix,
        );
      }
    });

    test('rejects 00000000000 and other invalid numbers', () {
      for (final bad in [
        '00000000000',
        '01312345678',
        '01612345678',
        '0101234567',
        '010123456789',
        '0101234567a',
        '',
        '12345',
      ]) {
        expect(
          ValidationManager.isValidEgyptianMobile(bad),
          isFalse,
          reason: bad,
        );
      }
    });
  });

  group('inventory filter row', () {
    for (final (locale, first, last) in [
      (const Locale('ar'), 'الكل', 'غير معروف'),
      (const Locale('en'), 'All', 'Unknown'),
    ]) {
      testWidgets(
        'all filters fully visible at 390px (${locale.languageCode})',
        (tester) async {
          tester.view.physicalSize = const Size(390, 800);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            MaterialApp(
              locale: locale,
              supportedLocales: const [Locale('ar'), Locale('en')],
              localizationsDelegates: const [
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              home: Scaffold(
                body: AdminInventoryTab(
                  products: const [
                    ProductEntity(
                      name: 'Mango',
                      nameAr: 'مانجو',
                      nameEn: 'Mango',
                      id: 'FAK-001',
                      code: 'FAK-001',
                      description: '',
                      price: 90,
                      isFeaturedItem: false,
                      expiryMonth: 0,
                      numberOfCalories: 0,
                      uintAmount: 1,
                      reviews: [],
                      stock: 5,
                    ),
                  ],
                ),
              ),
            ),
          );
          await tester.pump();
          for (final label in [first, last]) {
            final rect = tester.getRect(find.text(label));
            expect(rect.left, greaterThanOrEqualTo(0), reason: label);
            expect(rect.right, lessThanOrEqualTo(390), reason: label);
          }
          expect(tester.takeException(), isNull);
        },
      );
    }
  });
}
