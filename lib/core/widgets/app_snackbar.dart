import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/theming/app_text_styles.dart';
import 'package:fakahani/core/widgets/fakahani_icons.dart';
import 'package:flutter/material.dart';

/// One branded snackbar system for the whole app (redesign phase):
/// deep-plum floating card, yellow side bar, identity icon in a
/// tinted disc, ar/en RTL-correct (direction follows the locale),
/// optional action. Success / error / info differ only by icon
/// and disc tint — never by layout.
enum AppSnackbarKind { success, error, info }

abstract final class AppSnackbar {
  static void show(
    BuildContext context,
    String message, {
    AppSnackbarKind kind = AppSnackbarKind.info,
    String? actionLabel,
    VoidCallback? onAction,
    Duration? duration,

    /// Extra bottom clearance for screens with a sticky CTA bar
    /// taller than the floating nav (product details quantity +
    /// add-to-cart bar), so feedback never covers controls.
    double bottomClearance = 84,
  }) {
    final colors = context.colors;
    final (icon, disc) = switch (kind) {
      AppSnackbarKind.success => (FakahaniIconKind.check, colors.success),
      AppSnackbarKind.error => (FakahaniIconKind.error, colors.error),
      AppSnackbarKind.info => (FakahaniIconKind.info, colors.accent),
    };
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        duration: duration ?? const Duration(seconds: 3),
        elevation: 0,
        backgroundColor: Colors.transparent,
        padding: EdgeInsets.zero,
        // Sit above the floating bottom nav / product CTA so
        // success feedback never obscures interactive controls.
        margin: EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          AppSpacing.md +
              MediaQuery.paddingOf(context).bottom +
              bottomClearance,
        ),
        content: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF4A044E),
            borderRadius: BorderRadius.circular(AppRadius.xl),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF4A044E).withValues(alpha: 0.35),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: IntrinsicHeight(
            child: Row(
              children: [
                Container(
                  width: 6,
                  decoration: BoxDecoration(
                    color: colors.accent,
                    borderRadius: const BorderRadiusDirectional.horizontal(
                      start: Radius.circular(AppRadius.xl),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: disc.withValues(alpha: 0.22),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: FakahaniIcon(
                      icon,
                      size: 22,
                      color: Colors.white,
                      accentColor: colors.accent,
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.sm,
                    ),
                    child: Text(
                      message,
                      style: context.textStyles.bodyMedium.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                if (actionLabel != null && onAction != null)
                  TextButton(
                    onPressed: () {
                      messenger.hideCurrentSnackBar();
                      onAction();
                    },
                    child: Text(
                      actionLabel,
                      style: TextStyle(
                        color: colors.accent,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  )
                else
                  IconButton(
                    icon: const Icon(
                      Icons.close_rounded,
                      color: Colors.white70,
                      size: 20,
                    ),
                    onPressed: messenger.hideCurrentSnackBar,
                  ),
                const SizedBox(width: AppSpacing.xxs),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static void success(
    BuildContext context,
    String message, {
    double bottomClearance = 84,
  }) => show(
    context,
    message,
    kind: AppSnackbarKind.success,
    duration: const Duration(seconds: 2),
    bottomClearance: bottomClearance,
  );

  static void error(
    BuildContext context,
    String message, {
    double bottomClearance = 84,
  }) => show(
    context,
    message,
    kind: AppSnackbarKind.error,
    bottomClearance: bottomClearance,
  );

  static void info(BuildContext context, String message) =>
      show(context, message, kind: AppSnackbarKind.info);
}
