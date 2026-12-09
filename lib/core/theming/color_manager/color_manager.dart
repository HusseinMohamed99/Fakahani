import 'package:flutter/material.dart';

/// Legacy color names kept so existing feature screens compile
/// unchanged, remapped onto the approved magenta identity
/// (magenta #A21CAF / deep plum #4A044E / yellow #FACC15).
///
/// New code must use the semantic tokens in `AppColors` via
/// `context.colors` instead of adding names here. The old "green"
/// names now resolve to magenta-family values on purpose: that is
/// what re-skins the existing screens until Phase 3 rewrites them.
class ColorManager {
  // Approved identity.
  static const Color magenta = Color(0xFFA21CAF);
  static const Color deepPlum = Color(0xFF4A044E);
  static const Color accentYellow = Color(0xFFFACC15);
  static const Color lavenderWhite = Color(0xFFFDF4FF);

  // Legacy names, remapped to the identity.
  static const Color primaryGreen = magenta;
  static const Color brightGreen = Color(0xFFC026D3);
  static const Color lightGreen = Color(0xFFF0ABFC);
  static const Color lighterGreen = Color(0xFFFAE8FF);
  static const Color tealGreen = magenta;
  static const Color mediumGreen = Color(0xFF86198F);
  static const Color pureBlack = Color(0xFF330A38);
  static const Color darkBlack = Color(0xFF2A0A2E);
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color softWhite = lavenderWhite;
  static const Color offWhite = Color(0xFFE9D5F5);
  static const Color cardBackgroundColor = Color(0xFFFFFFFF);
  static const Color vibrantOrange = Color(0xFFF59E0B);
  static const Color softOrange = Color(0xFFFBBF24);
  static const Color softGray = Color(0xFFF5E8FA);
  static const Color darkGrey = Color(0xFF6B5570);
  static const Color grey = Color(0xFF8A7391);
  static const Color mediumGrey = Color(0xFF9B84A3);
  static const Color lightGrey = Color(0xFFCBB8D4);
  static const Color lighterGrey = Color(0xFFE9D5F5);
  static const Color brightRed = Color(0xFFE11D48);
  static const Color errorRed = Color(0xFFB00020);
  static const Color notificationShape = Color(0xFFFAE8FF);
  static const Color lighterBlue = Color(0xFFF5E8FA);
  static const Color lighterBackground = lavenderWhite;
  static const Color secondaryBackground = Color(0x7FF5E8FA);
  static const Color lightGreyishBrown = Color(0xFF9B84A3);
  static const Color yellowishBrown = accentYellow;
  static const Color greyishBlue = Color(0xFF8A7391);
  static const Color forestGreen = magenta;
  static const Color transparentGreen = Color(0x33A21CAF);
}
