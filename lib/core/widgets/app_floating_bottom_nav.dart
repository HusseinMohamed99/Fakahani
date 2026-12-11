import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/theming/app_text_styles.dart';
import 'package:fakahani/core/widgets/fakahani_icons.dart';
import 'package:flutter/material.dart';

/// One destination in [AppFloatingBottomNav].
@immutable
class AppNavItem {
  const AppNavItem({
    required this.icon,
    required this.label,
    this.badgeCount = 0,
    this.fakahaniIcon,
  });

  final IconData icon;

  /// Identity icon; when set it replaces the material [icon].
  final FakahaniIconKind? fakahaniIcon;
  final String label;
  final int badgeCount;
}

/// Floating pill bottom navigation from the approved identity.
/// Shell only: the owning screen keeps the selected index and the
/// tap handling (including side effects like refreshing the cart),
/// so wiring it in Phase 3 cannot break existing navigation.
class AppFloatingBottomNav extends StatelessWidget {
  const AppFloatingBottomNav({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onItemTapped,
  });

  final List<AppNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onItemTapped;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.xs,
          AppSpacing.md,
          AppSpacing.sm,
        ),
        padding: const EdgeInsets.all(AppSpacing.xs),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          boxShadow: [
            BoxShadow(
              color: colors.secondary.withValues(alpha: 0.14),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            for (var i = 0; i < items.length; i++)
              Expanded(
                child: _NavPill(
                  item: items[i],
                  isSelected: i == selectedIndex,
                  onTap: () => onItemTapped(i),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NavPill extends StatelessWidget {
  const _NavPill({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  final AppNavItem item;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final foreground = isSelected ? Colors.white : colors.onSurfaceVariant;
    return Material(
      color: isSelected ? colors.primary : Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Badge(
                isLabelVisible: item.badgeCount > 0,
                label: Text('${item.badgeCount}'),
                backgroundColor: colors.accent,
                textColor: colors.onAccent,
                child: item.fakahaniIcon != null
                    ? FakahaniIcon(
                        item.fakahaniIcon!,
                        size: 25,
                        color: foreground,
                      )
                    : Icon(item.icon, color: foreground, size: 24),
              ),
              const SizedBox(height: 2),
              Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textStyles.bodySmall.copyWith(
                  color: foreground,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
