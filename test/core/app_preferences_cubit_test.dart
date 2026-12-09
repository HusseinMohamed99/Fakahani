import 'package:fakahani/core/preferences/app_preferences_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppPreferencesCubit', () {
    test('defaults to light mode and Arabic with empty storage', () {
      final cubit = AppPreferencesCubit(
        reader: (_) => '',
        writer: (_, __) async => true,
      );
      expect(cubit.state.themeMode, ThemeMode.light);
      expect(cubit.state.locale, const Locale('ar'));
      cubit.close();
    });

    test('reads stored theme and language synchronously', () {
      final stored = {'themeMode': 'dark', 'language': 'en'};
      final cubit = AppPreferencesCubit(
        reader: (key) => stored[key] ?? '',
        writer: (_, __) async => true,
      );
      expect(cubit.state.themeMode, ThemeMode.dark);
      expect(cubit.state.locale, const Locale('en'));
      cubit.close();
    });

    test('unrecognized stored values fall back to defaults', () {
      final cubit = AppPreferencesCubit(
        reader: (_) => 'garbage',
        writer: (_, __) async => true,
      );
      expect(cubit.state.themeMode, ThemeMode.light);
      expect(cubit.state.locale, const Locale('ar'));
      cubit.close();
    });

    test('successful write keeps the optimistic state', () async {
      final stored = <String, String>{};
      final cubit = AppPreferencesCubit(
        reader: (key) => stored[key] ?? '',
        writer: (key, value) async {
          stored[key] = value;
          return true;
        },
      );
      await cubit.setThemeMode(ThemeMode.dark);
      await cubit.setLocale(const Locale('en'));
      expect(cubit.state.themeMode, ThemeMode.dark);
      expect(cubit.state.locale, const Locale('en'));
      expect(stored, {'themeMode': 'dark', 'language': 'en'});
      cubit.close();
    });

    test('failed write rolls back theme and language', () async {
      final cubit = AppPreferencesCubit(
        reader: (_) => '',
        writer: (_, __) async => false,
      );
      await cubit.setThemeMode(ThemeMode.dark);
      await cubit.setLocale(const Locale('en'));
      expect(cubit.state.themeMode, ThemeMode.light);
      expect(cubit.state.locale, const Locale('ar'));
      cubit.close();
    });

    test('throwing writer rolls back instead of crashing', () async {
      final cubit = AppPreferencesCubit(
        reader: (_) => '',
        writer: (_, __) async => throw StateError('disk full'),
      );
      await cubit.toggleTheme();
      expect(cubit.state.themeMode, ThemeMode.light);
      cubit.close();
    });

    test('unsupported locale is ignored', () async {
      final cubit = AppPreferencesCubit(
        reader: (_) => '',
        writer: (_, __) async => true,
      );
      await cubit.setLocale(const Locale('fr'));
      expect(cubit.state.locale, const Locale('ar'));
      cubit.close();
    });
  });
}
