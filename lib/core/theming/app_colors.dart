import 'package:flutter/material.dart';

/// Semantic color tokens for the approved Fakahani identity:
/// magenta primary, deep plum secondary, yellow accent, on a
/// lavender-white background. Raw hex values live only here (and in
/// the legacy [ColorManager] aliases); widgets read tokens through
/// `context.colors` and never hard-code `Color(0x...)`.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.secondary,
    required this.onSecondary,
    required this.accent,
    required this.onAccent,
    required this.background,
    required this.surface,
    required this.surfaceVariant,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.border,
    required this.error,
    required this.onError,
    required this.success,
    required this.warning,
    required this.shimmerBase,
    required this.shimmerHighlight,
  });

  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color secondary;
  final Color onSecondary;
  final Color accent;
  final Color onAccent;
  final Color background;
  final Color surface;
  final Color surfaceVariant;
  final Color onSurface;
  final Color onSurfaceVariant;
  final Color border;
  final Color error;
  final Color onError;
  final Color success;
  final Color warning;
  final Color shimmerBase;
  final Color shimmerHighlight;

  static const AppColors light = AppColors(
    primary: Color(0xFFA21CAF),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFFAE8FF),
    onPrimaryContainer: Color(0xFF701A75),
    secondary: Color(0xFF4A044E),
    onSecondary: Color(0xFFFFFFFF),
    accent: Color(0xFFFACC15),
    onAccent: Color(0xFF4A044E),
    background: Color(0xFFFDF4FF),
    surface: Color(0xFFFFFFFF),
    surfaceVariant: Color(0xFFF5E8FA),
    onSurface: Color(0xFF330A38),
    onSurfaceVariant: Color(0xFF6B5570),
    border: Color(0xFFE9D5F5),
    error: Color(0xFFB00020),
    onError: Color(0xFFFFFFFF),
    success: Color(0xFF1E7D32),
    warning: Color(0xFFF59E0B),
    shimmerBase: Color(0xFFF3E4F8),
    shimmerHighlight: Color(0xFFFFFFFF),
  );

  static const AppColors dark = AppColors(
    primary: Color(0xFFD946EF),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFF701A75),
    onPrimaryContainer: Color(0xFFFAE8FF),
    secondary: Color(0xFFF0ABFC),
    onSecondary: Color(0xFF4A044E),
    accent: Color(0xFFFACC15),
    onAccent: Color(0xFF4A044E),
    background: Color(0xFF1E0A24),
    surface: Color(0xFF2E1238),
    surfaceVariant: Color(0xFF3D1A4A),
    onSurface: Color(0xFFFDF4FF),
    onSurfaceVariant: Color(0xFFCBB8D4),
    border: Color(0xFF4A2A5A),
    error: Color(0xFFFF8A80),
    onError: Color(0xFF4A0000),
    success: Color(0xFF81C784),
    warning: Color(0xFFFFB74D),
    shimmerBase: Color(0xFF3D1A4A),
    shimmerHighlight: Color(0xFF5A2E6E),
  );

  @override
  AppColors copyWith({
    Color? primary,
    Color? onPrimary,
    Color? primaryContainer,
    Color? onPrimaryContainer,
    Color? secondary,
    Color? onSecondary,
    Color? accent,
    Color? onAccent,
    Color? background,
    Color? surface,
    Color? surfaceVariant,
    Color? onSurface,
    Color? onSurfaceVariant,
    Color? border,
    Color? error,
    Color? onError,
    Color? success,
    Color? warning,
    Color? shimmerBase,
    Color? shimmerHighlight,
  }) {
    return AppColors(
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      primaryContainer: primaryContainer ?? this.primaryContainer,
      onPrimaryContainer: onPrimaryContainer ?? this.onPrimaryContainer,
      secondary: secondary ?? this.secondary,
      onSecondary: onSecondary ?? this.onSecondary,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceVariant: surfaceVariant ?? this.surfaceVariant,
      onSurface: onSurface ?? this.onSurface,
      onSurfaceVariant: onSurfaceVariant ?? this.onSurfaceVariant,
      border: border ?? this.border,
      error: error ?? this.error,
      onError: onError ?? this.onError,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      shimmerBase: shimmerBase ?? this.shimmerBase,
      shimmerHighlight: shimmerHighlight ?? this.shimmerHighlight,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      primaryContainer: Color.lerp(
        primaryContainer,
        other.primaryContainer,
        t,
      )!,
      onPrimaryContainer: Color.lerp(
        onPrimaryContainer,
        other.onPrimaryContainer,
        t,
      )!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      onSecondary: Color.lerp(onSecondary, other.onSecondary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceVariant: Color.lerp(surfaceVariant, other.surfaceVariant, t)!,
      onSurface: Color.lerp(onSurface, other.onSurface, t)!,
      onSurfaceVariant: Color.lerp(
        onSurfaceVariant,
        other.onSurfaceVariant,
        t,
      )!,
      border: Color.lerp(border, other.border, t)!,
      error: Color.lerp(error, other.error, t)!,
      onError: Color.lerp(onError, other.onError, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      shimmerBase: Color.lerp(shimmerBase, other.shimmerBase, t)!,
      shimmerHighlight: Color.lerp(
        shimmerHighlight,
        other.shimmerHighlight,
        t,
      )!,
    );
  }
}

/// `context.colors.primary` — falls back to the light tokens when the
/// extension is missing (e.g. bare widget tests) instead of crashing.
extension AppColorsContextX on BuildContext {
  AppColors get colors =>
      Theme.of(this).extension<AppColors>() ?? AppColors.light;
}
