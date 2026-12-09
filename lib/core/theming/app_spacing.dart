import 'package:flutter/material.dart';

/// Spacing and radius tokens. Values are unscaled logical pixels;
/// responsive scaling, where a screen needs it, is applied once at
/// the use site — never baked into the token.
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;

  /// Horizontal page padding used by storefront screens.
  static const double pageHorizontal = 16;
}

abstract final class AppRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double pill = 999;
}

/// Ready-made spacers so screens stop hand-writing raw `SizedBox`es.
abstract final class Gaps {
  static const SizedBox h4 = SizedBox(height: AppSpacing.xxs);
  static const SizedBox h8 = SizedBox(height: AppSpacing.xs);
  static const SizedBox h12 = SizedBox(height: AppSpacing.sm);
  static const SizedBox h16 = SizedBox(height: AppSpacing.md);
  static const SizedBox h20 = SizedBox(height: AppSpacing.lg);
  static const SizedBox h24 = SizedBox(height: AppSpacing.xl);
  static const SizedBox h32 = SizedBox(height: AppSpacing.xxl);
  static const SizedBox w4 = SizedBox(width: AppSpacing.xxs);
  static const SizedBox w8 = SizedBox(width: AppSpacing.xs);
  static const SizedBox w12 = SizedBox(width: AppSpacing.sm);
  static const SizedBox w16 = SizedBox(width: AppSpacing.md);
  static const SizedBox w20 = SizedBox(width: AppSpacing.lg);
  static const SizedBox w24 = SizedBox(width: AppSpacing.xl);
  static const SizedBox w32 = SizedBox(width: AppSpacing.xxl);
}
