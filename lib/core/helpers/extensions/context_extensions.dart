import 'package:flutter/material.dart';

/// BuildContext shortcuts. Uses the `sizeOf`/`paddingOf` family so
/// widgets rebuild only for the values they actually read.
/// Theme tokens live in `context.colors` / `context.textStyles`
/// (defined beside their token classes) and strings in
/// `context.localization`.
extension ContextExtensions on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colorScheme => theme.colorScheme;
  TextTheme get textTheme => theme.textTheme;

  double get width => MediaQuery.sizeOf(this).width;
  double get height => MediaQuery.sizeOf(this).height;
  double get keyboardHeight => MediaQuery.viewInsetsOf(this).bottom;
  EdgeInsets get safePadding => MediaQuery.paddingOf(this);

  bool get isDarkMode => theme.brightness == Brightness.dark;
  bool get isArabic => Localizations.localeOf(this).languageCode == 'ar';
  bool get isRtl => Directionality.of(this) == TextDirection.rtl;
}
