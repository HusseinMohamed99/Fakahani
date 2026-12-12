import 'package:fakahani/core/helpers/constants/keys.dart';
import 'package:fakahani/core/networking/cache/caching_helper.dart';
import 'package:fakahani/core/preferences/app_preferences_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

typedef PreferenceReader = String Function(String key);
typedef PreferenceWriter = Future<bool> Function(String key, String value);

/// Language preference in Cubit form (the project keeps
/// Bloc/Cubit): initial state is read synchronously from the
/// already-initialized cache, updates are optimistic, and a
/// failed write rolls the state back. The app is light-only:
/// any legacy stored themeMode value is migrated to 'light'
/// on startup and otherwise ignored.
class AppPreferencesCubit extends Cubit<AppPreferencesState> {
  AppPreferencesCubit({PreferenceReader? reader, PreferenceWriter? writer})
    : _reader = reader ?? CachingHelper.getString,
      _writer = writer ?? CachingHelper.setData,
      super(
        AppPreferencesState(
          locale: _parseLocale(
            (reader ?? CachingHelper.getString)(SharedPrefKeys.language),
          ),
        ),
      ) {
    _migrateLegacyThemeMode();
  }

  final PreferenceReader _reader;
  final PreferenceWriter _writer;

  static const List<String> supportedLanguageCodes = ['ar', 'en'];

  Future<void> setLocale(Locale locale) async {
    if (!supportedLanguageCodes.contains(locale.languageCode)) return;
    if (locale.languageCode == state.locale.languageCode) return;
    final previous = state;
    emit(state.copyWith(locale: Locale(locale.languageCode)));
    final saved = await _write(SharedPrefKeys.language, locale.languageCode);
    if (!saved && !isClosed) emit(previous);
  }

  Future<bool> _write(String key, String value) async {
    try {
      return await _writer(key, value);
    } catch (_) {
      return false;
    }
  }

  static Locale _parseLocale(String stored) {
    return supportedLanguageCodes.contains(stored)
        ? Locale(stored)
        : const Locale('ar');
  }

  /// Legacy dark/system preference migration: overwrite any
  /// stored themeMode with 'light' so no stale value can
  /// resurrect dark mode. Fire-and-forget; failure is harmless
  /// because nothing reads the key anymore.
  void _migrateLegacyThemeMode() {
    try {
      if (_reader(SharedPrefKeys.themeMode) != 'light') {
        _writer(
          SharedPrefKeys.themeMode,
          'light',
        ).then((_) => true, onError: (_) => false);
      }
    } catch (_) {
      // Cache not ready in bare tests; nothing to migrate.
    }
  }

  /// Exposed for tests/diagnostics: the raw stored values.
  Map<String, String> get storedValues => {
    SharedPrefKeys.themeMode: _reader(SharedPrefKeys.themeMode),
    SharedPrefKeys.language: _reader(SharedPrefKeys.language),
  };
}
