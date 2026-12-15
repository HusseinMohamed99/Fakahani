import 'package:fakahani/core/preferences/app_preferences_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppPreferencesCubit (light-only)', () {
    test('defaults to Arabic with empty storage', () {
      final cubit = AppPreferencesCubit(
        reader: (_) => '',
        writer: (_, _) async => true,
      );
      expect(cubit.state.locale, const Locale('ar'));
      cubit.close();
    });

    test('legacy stored dark theme is migrated to light and ignored', () {
      final stored = {'themeMode': 'dark', 'language': 'en'};
      final cubit = AppPreferencesCubit(
        reader: (key) => stored[key] ?? '',
        writer: (key, value) async {
          stored[key] = value;
          return true;
        },
      );
      expect(cubit.state.locale, const Locale('en'));
      expect(stored['themeMode'], 'light');
      cubit.close();
    });

    test('unrecognized stored values fall back to Arabic', () {
      final cubit = AppPreferencesCubit(
        reader: (_) => 'garbage',
        writer: (_, _) async => true,
      );
      expect(cubit.state.locale, const Locale('ar'));
      cubit.close();
    });

    test('successful language write keeps the optimistic state', () async {
      final stored = <String, String>{};
      final cubit = AppPreferencesCubit(
        reader: (key) => stored[key] ?? '',
        writer: (key, value) async {
          stored[key] = value;
          return true;
        },
      );
      await cubit.setLocale(const Locale('en'));
      expect(cubit.state.locale, const Locale('en'));
      expect(stored['language'], 'en');
      await cubit.close();
    });

    test('failed language write rolls back', () async {
      final cubit = AppPreferencesCubit(
        reader: (_) => '',
        writer: (_, _) async => false,
      );
      await cubit.setLocale(const Locale('en'));
      expect(cubit.state.locale, const Locale('ar'));
      await cubit.close();
    });

    test('throwing writer rolls back instead of crashing', () async {
      final cubit = AppPreferencesCubit(
        reader: (_) => '',
        writer: (_, _) async => throw StateError('disk full'),
      );
      await cubit.setLocale(const Locale('en'));
      expect(cubit.state.locale, const Locale('ar'));
      await cubit.close();
    });

    test('unsupported locale is ignored', () async {
      final cubit = AppPreferencesCubit(
        reader: (_) => '',
        writer: (_, _) async => true,
      );
      await cubit.setLocale(const Locale('fr'));
      expect(cubit.state.locale, const Locale('ar'));
      await cubit.close();
    });
  });
}
