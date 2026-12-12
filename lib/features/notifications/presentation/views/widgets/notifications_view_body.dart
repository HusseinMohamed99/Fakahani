import 'dart:async';

import 'package:fakahani/core/di/dependency_injection.dart';
import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/navigation_extension.dart';
import 'package:fakahani/core/helpers/extensions/snack_bar_extension.dart';
import 'package:fakahani/core/notifications/push_notification_service.dart';
import 'package:fakahani/core/routing/routes.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/theming/app_text_styles.dart';
import 'package:fakahani/core/widgets/app_button.dart';
import 'package:fakahani/core/widgets/app_state_view.dart';
import 'package:fakahani/core/widgets/custom_primary_app_bar.dart';
import 'package:fakahani/features/notifications/presentation/logic/notifications_cubit.dart';
import 'package:fakahani/features/notifications/presentation/views/widgets/notifications_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Real notifications center: one entry per order reflecting
/// its current status, back-in-stock entries for alerts the
/// customer set, unread state persisted on-device, and a
/// first-visit push opt-in prompt. No offers feed exists in
/// the backend yet, so no offer notifications are invented.
class NotificationsViewBody extends StatefulWidget {
  const NotificationsViewBody({super.key, this.pushService});

  /// Injectable for tests; defaults to the DI singleton.
  final PushNotificationService? pushService;

  @override
  State<NotificationsViewBody> createState() => _NotificationsViewBodyState();
}

class _NotificationsViewBodyState extends State<NotificationsViewBody> {
  PushNotificationService? get _push =>
      widget.pushService ??
      (getIt.isRegistered<PushNotificationService>()
          ? getIt<PushNotificationService>()
          : null);

  bool _promptVisible = false;

  @override
  void initState() {
    super.initState();
    final push = _push;
    _promptVisible = push != null && !push.isEnabled && !push.promptDismissed;
  }

  Future<void> _enablePush() async {
    final push = _push;
    if (push == null) return;
    final granted = await push.requestPermissionAndRegister();
    await push.setEnabled(granted);
    if (!mounted) return;
    setState(() => _promptVisible = false);
    context.showSnackBar(
      granted
          ? context.localization.notifications_enabled
          : context.localization.notification_permission_denied,
    );
  }

  Future<void> _dismissPrompt() async {
    await _push?.setEnabled(false);
    if (mounted) setState(() => _promptVisible = false);
  }

  @override
  Widget build(BuildContext context) {
    final localization = context.localization;
    return Column(
      children: [
        CustomPrimaryAppBar(
          title: localization.notifications,
          isNotifications: false,
        ),
        Gaps.h16,
        if (_promptVisible) ...[
          _PushPromptCard(
            onEnable: () => unawaited(_enablePush()),
            onDismiss: () => unawaited(_dismissPrompt()),
          ),
          Gaps.h16,
        ],
        Expanded(
          child: BlocBuilder<NotificationsCubit, NotificationsState>(
            builder: (context, state) {
              if (state.isLoading && state.items.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state.errorMessage != null && state.items.isEmpty) {
                return AppStateView.error(
                  title: localization.notifications_load_failed,
                  message: localization.something_went_wrong,
                );
              }
              if (state.items.isEmpty) {
                return AppStateView.empty(
                  title: localization.notifications_empty,
                  message: localization.notifications_empty_message,
                  icon: Icons.notifications_none_outlined,
                );
              }
              return Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${localization.unread}: ${state.unreadCount}',
                        style: context.textStyles.labelLarge,
                      ),
                      TextButton(
                        key: const ValueKey('mark-all-read-button'),
                        onPressed: state.unreadCount == 0
                            ? null
                            : () => unawaited(
                                context
                                    .read<NotificationsCubit>()
                                    .markAllRead(),
                              ),
                        child: Text(localization.mark_all_read),
                      ),
                    ],
                  ),
                  Expanded(
                    child: ListView.separated(
                      itemCount: state.items.length,
                      separatorBuilder: (context, index) => Gaps.h12,
                      itemBuilder: (context, index) {
                        final item = state.items[index];
                        return NotificationsItem(
                          notification: item,
                          onTap: () {
                            unawaited(
                              context.read<NotificationsCubit>().markRead(
                                item.id,
                              ),
                            );
                            // Stock-back entries have no order to
                            // open; tapping only marks them read.
                            if (!item.isStockBack && item.order != null) {
                              context.pushNamed(
                                Routes.orderDetailsView,
                                arguments: item.order,
                              );
                            }
                          },
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _PushPromptCard extends StatelessWidget {
  const _PushPromptCard({required this.onEnable, required this.onDismiss});

  final VoidCallback onEnable;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final localization = context.localization;
    final colors = context.colors;
    return Container(
      key: const ValueKey('push-prompt-card'),
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.notifications_active_outlined, color: colors.primary),
              Gaps.w8,
              Expanded(
                child: Text(
                  localization.enable_notifications,
                  style: context.textStyles.titleMedium,
                ),
              ),
            ],
          ),
          Gaps.h8,
          Text(
            localization.enable_notifications_message,
            style: context.textStyles.bodyMedium.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          Gaps.h12,
          Row(
            children: [
              Expanded(
                child: AppButton.primary(
                  key: const ValueKey('enable-push-button'),
                  label: localization.enable_notifications,
                  onPressed: onEnable,
                ),
              ),
              Gaps.w12,
              AppButton.text(
                key: const ValueKey('dismiss-push-button'),
                label: localization.not_now,
                onPressed: onDismiss,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
