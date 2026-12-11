import 'package:fakahani/core/preferences/app_preferences_cubit.dart';
import 'package:fakahani/core/preferences/app_preferences_state.dart';
import 'package:fakahani/core/theming/theming_manager.dart';
import 'package:fakahani/features/home/presentation/views/widgets/preferences_settings_widgets.dart';
import 'package:fakahani/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

/// Hosts the settings tiles the same way FakahaniApp does: the
/// preferences cubit sits above MaterialApp and drives its locale
/// and themeMode, so switching in the UI rebuilds the whole app.
Widget _host(
  AppPreferencesCubit cubit, {
  Future<bool> Function()? onDeleteAccount,
}) {
  return BlocProvider<AppPreferencesCubit>.value(
    value: cubit,
    child: BlocBuilder<AppPreferencesCubit, AppPreferencesState>(
      builder: (context, preferences) {
        return MaterialApp(
          theme: ThemingManager.light(),
          darkTheme: ThemingManager.dark(),
          themeMode: preferences.themeMode,
          locale: preferences.locale,
          localizationsDelegates: const [
            S.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: S.delegate.supportedLocales,
          home: Scaffold(
            body: ListView(
              children: [
                const LanguageSettingsTile(),
                const ThemeSettingsTile(),
                DeleteAccountTile(
                  onDeleteAccount: onDeleteAccount ?? () async => true,
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

AppPreferencesCubit _cubit(Map<String, String> stored) {
  return AppPreferencesCubit(
    reader: (key) => stored[key] ?? '',
    writer: (key, value) async {
      stored[key] = value;
      return true;
    },
  );
}

void main() {
  group('LanguageSettingsTile', () {
    testWidgets('switches Arabic to English, RTL to LTR, and persists', (
      tester,
    ) async {
      final stored = <String, String>{};
      final cubit = _cubit(stored);
      addTearDown(cubit.close);
      await tester.pumpWidget(_host(cubit));
      await tester.pumpAndSettle();

      expect(find.text('اللغة'), findsOneWidget);
      expect(
        Directionality.of(
          tester.element(find.byKey(const ValueKey('language-settings-tile'))),
        ),
        TextDirection.rtl,
      );

      await tester.tap(find.byKey(const ValueKey('language-settings-tile')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('language-option-en')));
      await tester.pumpAndSettle();

      expect(cubit.state.locale, const Locale('en'));
      expect(stored['language'], 'en');
      expect(find.text('Language'), findsOneWidget);
      expect(
        Directionality.of(
          tester.element(find.byKey(const ValueKey('language-settings-tile'))),
        ),
        TextDirection.ltr,
      );
    });
  });

  group('ThemeSettingsTile', () {
    testWidgets('switches light to dark to system and persists', (
      tester,
    ) async {
      final stored = <String, String>{};
      final cubit = _cubit(stored);
      addTearDown(cubit.close);
      await tester.pumpWidget(_host(cubit));
      await tester.pumpAndSettle();
      expect(cubit.state.themeMode, ThemeMode.light);

      await tester.tap(find.byKey(const ValueKey('theme-settings-tile')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('theme-option-dark')));
      await tester.pumpAndSettle();

      expect(cubit.state.themeMode, ThemeMode.dark);
      expect(stored['themeMode'], 'dark');
      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.themeMode, ThemeMode.dark);

      await tester.tap(find.byKey(const ValueKey('theme-settings-tile')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('theme-option-system')));
      await tester.pumpAndSettle();

      expect(cubit.state.themeMode, ThemeMode.system);
      expect(stored['themeMode'], 'system');
    });
  });

  group('DeleteAccountTile', () {
    testWidgets('cancel does not delete, confirm deletes once', (tester) async {
      var deletions = 0;
      final cubit = _cubit(<String, String>{});
      addTearDown(cubit.close);
      await tester.pumpWidget(
        _host(
          cubit,
          onDeleteAccount: () async {
            deletions++;
            return true;
          },
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('delete-account-tile')));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('delete-account-cancel')));
      await tester.pumpAndSettle();
      expect(deletions, 0);

      await tester.tap(find.byKey(const ValueKey('delete-account-tile')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('delete-account-confirm')));
      await tester.pumpAndSettle();
      expect(deletions, 1);
    });
  });
}
