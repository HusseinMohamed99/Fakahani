import 'package:fakahani/core/theming/theming_manager.dart';
import 'package:fakahani/core/widgets/fakahani_icons.dart';
import 'package:fakahani/core/widgets/app_button.dart';
import 'package:fakahani/core/widgets/app_floating_bottom_nav.dart';
import 'package:fakahani/core/widgets/app_product_card.dart';
import 'package:fakahani/core/widgets/app_state_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child) {
  return MaterialApp(
    theme: ThemingManager.light(),
    home: Scaffold(body: child),
  );
}

void main() {
  group('AppButton', () {
    testWidgets('primary fires onPressed', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _host(AppButton.primary(label: 'اطلب', onPressed: () => taps++)),
      );
      await tester.tap(find.text('اطلب'));
      expect(taps, 1);
    });

    testWidgets('loading disables the button and hides the label', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        _host(
          AppButton.primary(
            label: 'اطلب',
            isLoading: true,
            onPressed: () => taps++,
          ),
        ),
      );
      expect(find.text('اطلب'), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.byType(ElevatedButton));
      expect(taps, 0);
    });
  });

  group('AppProductCard', () {
    testWidgets('quantity 0 shows add; tapping it calls onAdd', (tester) async {
      var added = 0;
      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 180,
            height: 320,
            child: AppProductCard(
              name: 'مانجو عويس',
              priceLabel: '55 جنيه',
              weightLabel: '1 كجم',
              rating: 4.8,
              onAdd: () => added++,
            ),
          ),
        ),
      );
      expect(find.text('مانجو عويس'), findsOneWidget);
      expect(find.text('55 جنيه'), findsOneWidget);
      expect(find.byIcon(Icons.add), findsOneWidget);
      await tester.tap(find.byIcon(Icons.add));
      expect(added, 1);
    });

    testWidgets('quantity > 0 morphs into a counter', (tester) async {
      var incremented = 0;
      var decremented = 0;
      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 180,
            height: 320,
            child: AppProductCard(
              name: 'فراولة طازجة',
              priceLabel: '40 جنيه',
              quantity: 2,
              onIncrement: () => incremented++,
              onDecrement: () => decremented++,
            ),
          ),
        ),
      );
      expect(find.text('2'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.add));
      await tester.tap(find.byIcon(Icons.remove));
      expect(incremented, 1);
      expect(decremented, 1);
    });

    testWidgets('missing image shows the fallback, never a broken box', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const SizedBox(
            width: 180,
            height: 320,
            child: AppProductCard(name: 'عنب', priceLabel: '60 جنيه'),
          ),
        ),
      );
      // Identity leaf fallback, never a broken-image symbol.
      expect(find.byIcon(Icons.image_not_supported_outlined), findsNothing);
      expect(find.byType(FakahaniIcon), findsWidgets);
    });
  });

  group('AppFloatingBottomNav', () {
    testWidgets('reports the tapped index', (tester) async {
      int? tapped;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemingManager.light(),
          home: Scaffold(
            bottomNavigationBar: AppFloatingBottomNav(
              selectedIndex: 0,
              onItemTapped: (index) => tapped = index,
              items: const [
                AppNavItem(icon: Icons.home, label: 'الرئيسية'),
                AppNavItem(
                  icon: Icons.shopping_cart,
                  label: 'السلة',
                  badgeCount: 3,
                ),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text('السلة'));
      expect(tapped, 1);
      expect(find.text('3'), findsOneWidget);
    });
  });

  group('AppStateView', () {
    testWidgets('error state shows title, message and action', (tester) async {
      var retried = 0;
      await tester.pumpWidget(
        _host(
          AppStateView.error(
            title: 'حصلت مشكلة',
            message: 'حاول تاني',
            actionLabel: 'إعادة المحاولة',
            onAction: () => retried++,
          ),
        ),
      );
      expect(find.text('حصلت مشكلة'), findsOneWidget);
      await tester.tap(find.text('إعادة المحاولة'));
      expect(retried, 1);
    });
  });
}
