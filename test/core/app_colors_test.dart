import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/theming_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppColors identity tokens', () {
    test('light uses the approved magenta/plum/yellow identity', () {
      expect(AppColors.light.primary, const Color(0xFFA21CAF));
      expect(AppColors.light.secondary, const Color(0xFF4A044E));
      expect(AppColors.light.accent, const Color(0xFFFACC15));
    });

    test('copyWith overrides only the given token', () {
      final changed = AppColors.light.copyWith(primary: Colors.teal);
      expect(changed.primary, Colors.teal);
      expect(changed.secondary, AppColors.light.secondary);
    });

    test('lerp at t=0 and t=1 returns the endpoints', () {
      final other = AppColors.light.copyWith(primary: Colors.teal);
      expect(AppColors.light.lerp(other, 0).primary, AppColors.light.primary);
      expect(AppColors.light.lerp(other, 1).primary, const Color(0xFF009688));
    });
  });

  group('ThemingManager', () {
    test('light-only theme registers the token extensions', () {
      expect(
        ThemingManager.light().extension<AppColors>(),
        same(AppColors.light),
      );
      expect(ThemingManager.light().brightness, Brightness.light);
      expect(
        ThemingManager.light().scaffoldBackgroundColor,
        AppColors.light.background,
      );
    });
  });
}
