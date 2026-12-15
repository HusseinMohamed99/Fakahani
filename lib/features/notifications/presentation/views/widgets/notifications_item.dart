import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/theming/app_text_styles.dart';
import 'package:fakahani/core/widgets/fakahani_icons.dart';
import 'package:fakahani/features/checkout/presentation/views/widgets/order_status_timeline.dart';
import 'package:fakahani/features/notifications/domain/app_notification.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;

/// One real notification: an order's current status. Unread
/// items carry a magenta dot and a tinted background.
class NotificationsItem extends StatelessWidget {
  const NotificationsItem({
    super.key,
    required this.notification,
    required this.onTap,
  });

  final AppNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final localization = context.localization;
    final colors = context.colors;
    final dateLabel = DateFormat.yMMMd(
      Localizations.localeOf(context).languageCode,
    ).add_jm().format(notification.date);
    final shortId = notification.orderId.length > 8
        ? notification.orderId.substring(0, 8)
        : notification.orderId;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return Card(
      margin: EdgeInsets.zero,
      color: notification.isRead ? colors.surface : colors.primaryContainer,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: colors.border),
      ),
      child: InkWell(
        key: ValueKey('notification-${notification.id}'),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: colors.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: colors.border),
                ),
                child: notification.isStockBack
                    ? FakahaniIcon(
                        FakahaniIconKind.leaf,
                        color: colors.primary,
                        accentColor: colors.accent,
                      )
                    : Icon(notification.status!.icon, color: colors.primary),
              ),
              Gaps.w12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      notification.isStockBack
                          ? (isArabic ? 'رجع متوفر' : 'Back in stock')
                          : localization.order_update_notification,
                      style: context.textStyles.bodyLarge.copyWith(
                        fontWeight: notification.isRead
                            ? FontWeight.w400
                            : FontWeight.w800,
                      ),
                    ),
                    Gaps.h4,
                    Text(
                      notification.isStockBack
                          ? () {
                              final name = notification.productNameFor(
                                isArabic: isArabic,
                              );
                              final suffix = isArabic
                                  ? ' رجع متوفر، اطلبه دلوقتي'
                                  : ' is back in stock — order it now';
                              return '$name$suffix';
                            }()
                          : '${localization.order_number} #$shortId · '
                                '${notification.status!.label(context)}',
                      style: context.textStyles.bodyMedium.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    Gaps.h4,
                    Text(
                      dateLabel,
                      style: context.textStyles.bodySmall.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (!notification.isRead)
                Container(
                  key: const ValueKey('notification-unread-dot'),
                  width: 10,
                  height: 10,
                  margin: const EdgeInsets.only(top: AppSpacing.xxs),
                  decoration: BoxDecoration(
                    color: colors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
