import 'package:fakahani/core/theming/theming_manager.dart';
import 'package:fakahani/core/widgets/app_avatar.dart';
import 'package:fakahani/core/widgets/app_snackbar.dart';
import 'package:fakahani/core/widgets/fakahani_icons.dart';
import 'package:fakahani/features/auth/presentation/widgets/auth_hero_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child, {Locale locale = const Locale('ar')}) {
  return MaterialApp(
    theme: ThemingManager.light(),
    locale: locale,
    home: Scaffold(body: child),
  );
}

void main() {
  group('redesign identity widgets', () {
    testWidgets('every FakahaniIcon kind renders', (tester) async {
      await tester.pumpWidget(
        _host(
          Wrap(
            children: [
              for (final kind in FakahaniIconKind.values)
                FakahaniIcon(kind, size: 28),
            ],
          ),
        ),
      );
      expect(
        find.byType(FakahaniIcon),
        findsNWidgets(FakahaniIconKind.values.length),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('monogram shows the fa letter', (tester) async {
      await tester.pumpWidget(_host(const FakahaniMonogram()));
      expect(find.text('ف'), findsOneWidget);
    });

    testWidgets('auth hero shell shows title, subtitle and card child', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const AuthHeroShell(
            title: 'أهلًا بيك في فاكهاني',
            subtitle: 'سجّل دخولك',
            child: Text('form-here'),
          ),
        ),
      );
      expect(find.text('أهلًا بيك في فاكهاني'), findsOneWidget);
      expect(find.text('form-here'), findsOneWidget);
      expect(find.byType(FakahaniMonogram), findsOneWidget);
    });

    testWidgets('avatar without photo shows initials, never broken image', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(const AppAvatar(name: 'Hussein Mohamed', imageUrl: '')),
      );
      expect(find.text('HM'), findsOneWidget);
      expect(find.byIcon(Icons.image_not_supported_outlined), findsNothing);
      await tester.pumpWidget(_host(const AppAvatar(name: '', imageUrl: null)));
      expect(find.text('ف'), findsOneWidget);
    });

    testWidgets('auth hero uses light status bar and directional back', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          AuthHeroShell(
            title: 'أهلًا',
            subtitle: 'سجّل دخولك',
            onBack: () {},
            child: const Text('form'),
          ),
        ),
      );
      final region = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
        find.byType(AnnotatedRegion<SystemUiOverlayStyle>).first,
      );
      expect(region.value.statusBarIconBrightness, Brightness.light);
      // Single directional icon; framework mirrors it in RTL.
      expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);
      expect(find.byIcon(Icons.arrow_forward_rounded), findsNothing);
    });

    testWidgets('branded snackbar success/error/info render message', (
      tester,
    ) async {
      for (final show in [
        AppSnackbar.success,
        AppSnackbar.error,
        AppSnackbar.info,
      ]) {
        await tester.pumpWidget(
          _host(
            Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => show(context, 'تم بنجاح'),
                child: const Text('go'),
              ),
            ),
          ),
        );
        await tester.tap(find.text('go'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.text('تم بنجاح'), findsOneWidget);
        expect(find.byType(FakahaniIcon), findsOneWidget);
        await tester.pump(const Duration(seconds: 4));
        await tester.pumpAndSettle();
      }
    });
  });
}
