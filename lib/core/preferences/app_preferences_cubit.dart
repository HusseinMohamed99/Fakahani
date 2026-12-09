import 'package:fakahani/core/helpers/constants/keys.dart';
import 'package:fakahani/core/networking/cache/caching_helper.dart';
import 'package:fakahani/core/preferences/app_preferences_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

typedef PreferenceReader = String Function(String key);
typedef PreferenceWriter = Future<bool> Function(String key, String value);

/// Theme/language preferences in Cubit form (the project keeps
/// Bloc/Cubit): initial state is read synchronously from the
/// already-initialized cache so there is no theme flash, updates
/// are optimistic, and a failed write rolls the state back.
/// Stored values are parsed defensively — anything unrecognized
/// falls back to light mode / Arabic, the app's current defaults.
class AppPreferencesCubit extends Cubit<AppPreferencesState> {
  AppPreferencesCubit({PreferenceReader? reader, PreferenceWriter? writer})
      : _reader = reader ?? CachingHelper.getString,
        _writer = writer ?? CachingHelper.setData,
        super(
          AppPreferencesState(
            themeMode: _parseThemeMode(
              (reader ?? CachingHelper.getString)(SharedPrefKeys.themeMode),
            ),
            locale: _parseLocale(
              (reader ?? CachingHelper.getString)(SharedPrefKeys.language),
            ),
          ),
        );

  final PreferenceReader _reader;
  final PreferenceWriter _writer;

  static const List<String> supportedLanguageCodes = ['ar', 'en'];

  Future<void> setThemeMode(ThemeMode mode) async {
    if (mode == state.themeMode) return;
    final previous = state;
    emit(state.copyWith(themeMode: mode));
    final saved = await _write(SharedPrefKeys.themeMode, mode.name);
    if (!saved && !isClosed) emit(previous);
  }

  Future<void> toggleTheme() {
    return setThemeMode(
      state.themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark,
    );
  }

  Future<void> setLocale(Locale locale) async {
    if (!supportedLanguageCodes.contains(locale.languageCode)) return;
    if (locale.languageCode == state.locale.languageCode) return;
    final previous = state;
    emit(state.copyWith(locale: Locale(locale.languageCode)));
    final saved =
        await _write(SharedPrefKeys.language, locale.languageCode);
    if (!saved && !isClosed) emit(previous);
  }

  Future<bool> _write(String key, String value) async {
    try {
      return await _writer(key, value);
    } catch (_) {
      return false;
    }
  }

  static ThemeMode _parseThemeMode(String stored) {
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == stored,
      orElse: () => ThemeMode.light,
    );
  }

  static Locale _parseLocale(String stored) {
    return supportedLanguageCodes.contains(stored)
        ? Locale(stored)
        : const Locale('ar');
  }

  /// Exposed for tests/diagnostics: the raw stored values.
  Map<String, String> get storedValues => {
        SharedPrefKeys.themeMode: _reader(SharedPrefKeys.themeMode),
        SharedPrefKeys.language: _reader(SharedPrefKeys.language),
      };
}
