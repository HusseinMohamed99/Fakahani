import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// Theme mode + language, held as Flutter's own types so
/// `MaterialApp` consumes the state directly.
class AppPreferencesState extends Equatable {
  const AppPreferencesState({
    this.themeMode = ThemeMode.light,
    this.locale = const Locale('ar'),
  });

  final ThemeMode themeMode;
  final Locale locale;

  AppPreferencesState copyWith({ThemeMode? themeMode, Locale? locale}) {
    return AppPreferencesState(
      themeMode: themeMode ?? this.themeMode,
      locale: locale ?? this.locale,
    );
  }

  @override
  List<Object?> get props => [themeMode, locale];
}
