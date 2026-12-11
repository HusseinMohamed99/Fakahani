import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/theming/app_text_styles.dart';
import 'package:fakahani/core/widgets/app_button.dart';
import 'package:flutter/material.dart';

enum AppStateKind { empty, error, offline }

/// Full-area empty / error / offline state with an optional action.
/// One component so every screen explains "nothing here" the same way.
class AppStateView extends StatelessWidget {
  const AppStateView.empty({
    super.key,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.icon = Icons.shopping_basket_outlined,
  }) : kind = AppStateKind.empty;

  const AppStateView.error({
    super.key,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.icon = Icons.error_outline,
  }) : kind = AppStateKind.error;

  const AppStateView.offline({
    super.key,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.icon = Icons.wifi_off_outlined,
  }) : kind = AppStateKind.offline;

  final AppStateKind kind;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final iconColor = kind == AppStateKind.error
        ? colors.error
        : colors.primary;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 42, color: iconColor),
            ),
            Gaps.h20,
            Text(
              title,
              textAlign: TextAlign.center,
              style: context.textStyles.titleLarge,
            ),
            if (message != null) ...[
              Gaps.h8,
              Text(
                message!,
                textAlign: TextAlign.center,
                style: context.textStyles.bodyMedium.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
            if (actionLabel != null) ...[
              Gaps.h24,
              AppButton.primary(
                label: actionLabel!,
                onPressed: onAction,
                fullWidth: false,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
