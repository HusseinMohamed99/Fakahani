import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// Language preference (the app is light-only; there is no
/// theme mode anymore). Held as Flutter's own [Locale] so
/// `MaterialApp` consumes the state directly.
class AppPreferencesState extends Equatable {
  const AppPreferencesState({this.locale = const Locale('ar')});

  final Locale locale;

  AppPreferencesState copyWith({Locale? locale}) {
    return AppPreferencesState(locale: locale ?? this.locale);
  }

  @override
  List<Object?> get props => [locale];
}
