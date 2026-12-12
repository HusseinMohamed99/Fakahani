import 'package:fakahani/core/preferences/app_preferences_cubit.dart';
import 'package:fakahani/core/theming/theming_manager.dart';
import 'package:fakahani/core/widgets/fakahani_icons.dart';
import 'package:fakahani/features/on_boarding/presentation/views/widgets/on_boarding_view_body.dart';
import 'package:fakahani/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Locale locale) {
  return BlocProvider(
    create: (_) => AppPreferencesCubit(
      reader: (_) => locale.languageCode,
      writer: (_, __) async => true,
    ),
    child: MaterialApp(
      theme: ThemingManager.light(),
      locale: locale,
      localizationsDelegates: const [
        S.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: S.delegate.supportedLocales,
      home: const Scaffold(body: OnBoardingViewBody()),
    ),
  );
}

void main() {
  group('onboarding redesign', () {
    testWidgets('Arabic welcome page: monogram, chips, skip, next', (
      tester,
    ) async {
      await tester.pumpWidget(_host(const Locale('ar')));
      await tester.pump();
      expect(find.text('فاكهاني'), findsOneWidget);
      expect(find.byType(FakahaniMonogram), findsWidgets);
      expect(find.text('قطفة النهاردة'), findsOneWidget);
      expect(find.text('تخط'), findsOneWidget);
      expect(find.text('التالي'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('next advances through ripeness to delivery page', (
      tester,
    ) async {
      await tester.pumpWidget(_host(const Locale('ar')));
      await tester.pump();
      await tester.tap(find.text('التالي'));
      await tester.pumpAndSettle();
      expect(find.text('هتاكلها إمتى؟'), findsOneWidget);
      expect(find.text('جاهزة النهاردة'), findsOneWidget);
      await tester.tap(find.text('التالي'));
      await tester.pumpAndSettle();
      expect(find.text('طلبك يوصل وانت مرتاح'), findsOneWidget);
      expect(find.text('ابدأ الآن'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('English welcome page renders LTR copy', (tester) async {
      await tester.pumpWidget(_host(const Locale('en')));
      await tester.pump();
      expect(find.text('Fakahani'), findsOneWidget);
      expect(find.text('Cash on delivery'), findsOneWidget);
      expect(find.text('Next'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
    testWidgets('small height: ripeness cards clear the nav chrome', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_host(const Locale('ar')));
      await tester.pump();
      await tester.tap(find.text('التالي'));
      await tester.pumpAndSettle();
      final cardBottom = tester.getBottomLeft(find.text('تتاكل على طول')).dy;
      final progressTop = tester
          .getTopLeft(find.byType(LinearProgressIndicator))
          .dy;
      expect(cardBottom, lessThanOrEqualTo(progressTop));
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('التالي'));
      await tester.pumpAndSettle();
      expect(find.text('ابدأ الآن'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
