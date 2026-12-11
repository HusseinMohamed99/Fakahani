import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/theming/app_text_styles.dart';
import 'package:fakahani/core/widgets/fakahani_icons.dart';
import 'package:flutter/material.dart';

/// Creative-and-catchy auth shell shared by login and signup so
/// the two screens are one consistent identity: deep-plum to
/// magenta gradient hero with fruit-disc decorations and the
/// ف monogram, then the form in a floating surface card.
/// Presentation only — all auth logic stays in the cubits.
class AuthHeroShell extends StatelessWidget {
  const AuthHeroShell({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
    this.onBack,
  });

  final String title;
  final String subtitle;
  final Widget child;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF4A044E), Color(0xFF701A75), Color(0xFFA21CAF)],
          stops: [0, 0.55, 1],
        ),
      ),
      child: Stack(
        children: [
          // Fruit-disc decorations (abstract, no characters).
          PositionedDirectional(
            top: -46,
            end: -30,
            child: _Disc(size: 150, color: colors.accent, alpha: 0.16),
          ),
          PositionedDirectional(
            top: 70,
            start: -52,
            child: _Disc(size: 130, color: Colors.white, alpha: 0.10),
          ),
          PositionedDirectional(
            top: 150,
            end: 26,
            child: _Disc(size: 34, color: colors.accent, alpha: 0.85),
          ),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.xl,
              ),
              children: [
                Row(
                  children: [
                    if (onBack != null)
                      IconButton(
                        onPressed: onBack,
                        icon: Icon(
                          isArabic
                              ? Icons.arrow_forward_rounded
                              : Icons.arrow_back_rounded,
                          color: Colors.white,
                        ),
                      ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xxs,
                      ),
                      decoration: BoxDecoration(
                        color: colors.accent,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Text(
                        isArabic ? 'فاكهة طازة كل يوم' : 'Fresh fruit daily',
                        style: context.textStyles.bodySmall.copyWith(
                          color: colors.onAccent,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                Gaps.h16,
                const Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FakahaniMonogram(size: 68),
                ),
                Gaps.h16,
                Text(
                  title,
                  style: context.textStyles.displayLarge.copyWith(
                    color: Colors.white,
                  ),
                ),
                Gaps.h4,
                Text(
                  subtitle,
                  style: context.textStyles.bodyLarge.copyWith(
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
                Gaps.h24,
                Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.xxl),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF4A044E).withValues(alpha: 0.35),
                        blurRadius: 28,
                        offset: const Offset(0, 14),
                      ),
                    ],
                  ),
                  child: child,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Disc extends StatelessWidget {
  const _Disc({required this.size, required this.color, required this.alpha});

  final double size;
  final Color color;
  final double alpha;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: alpha),
        shape: BoxShape.circle,
      ),
    );
  }
}
