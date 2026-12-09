import 'dart:async';

import 'package:fakahani/core/di/dependency_injection.dart';
import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/snack_bar_extension.dart';
import 'package:fakahani/core/notifications/push_notification_service.dart';
import 'package:fakahani/core/preferences/app_preferences_cubit.dart';
import 'package:fakahani/core/preferences/app_preferences_state.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/theming/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Settings entries for language, theme and account deletion.
///
/// Language/theme read and write [AppPreferencesCubit], which is
/// provided above `MaterialApp`, so a change here rebuilds the whole
/// app with the new locale (RTL/LTR included) or theme mode and is
/// persisted by the cubit. Deletion is delegated to a callback so
/// this widget stays testable without Firebase; the profile screen
/// wires it to the auth service and handles navigation.

class LanguageSettingsTile extends StatelessWidget {
  const LanguageSettingsTile({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppPreferencesCubit, AppPreferencesState>(
      builder: (context, preferences) {
        final localization = context.localization;
        final isArabic = preferences.locale.languageCode == 'ar';
        return _SettingsTile(
          tileKey: const ValueKey('language-settings-tile'),
          icon: Icons.language_rounded,
          title: localization.language,
          trailingLabel:
              isArabic ? localization.arabic : localization.english,
          onTap: () => _showLanguageSheet(context, preferences),
        );
      },
    );
  }

  void _showLanguageSheet(
    BuildContext context,
    AppPreferencesState preferences,
  ) {
    final localization = context.localization;
    final cubit = context.read<AppPreferencesCubit>();
    _showOptionsSheet(
      context,
      title: localization.language,
      children: [
        _OptionTile(
          tileKey: const ValueKey('language-option-ar'),
          icon: Icons.translate_rounded,
          label: localization.arabic,
          isSelected: preferences.locale.languageCode == 'ar',
          onTap: () {
            unawaited(cubit.setLocale(const Locale('ar')));
            Navigator.of(context).pop();
          },
        ),
        _OptionTile(
          tileKey: const ValueKey('language-option-en'),
          icon: Icons.translate_rounded,
          label: localization.english,
          isSelected: preferences.locale.languageCode == 'en',
          onTap: () {
            unawaited(cubit.setLocale(const Locale('en')));
            Navigator.of(context).pop();
          },
        ),
      ],
    );
  }
}

class ThemeSettingsTile extends StatelessWidget {
  const ThemeSettingsTile({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppPreferencesCubit, AppPreferencesState>(
      builder: (context, preferences) {
        final localization = context.localization;
        return _SettingsTile(
          tileKey: const ValueKey('theme-settings-tile'),
          icon: Icons.brightness_6_outlined,
          title: localization.theme_mode,
          trailingLabel: _themeLabel(context, preferences.themeMode),
          onTap: () => _showThemeSheet(context, preferences),
        );
      },
    );
  }

  void _showThemeSheet(
    BuildContext context,
    AppPreferencesState preferences,
  ) {
    final localization = context.localization;
    final cubit = context.read<AppPreferencesCubit>();
    _showOptionsSheet(
      context,
      title: localization.theme_mode,
      children: [
        for (final mode in ThemeMode.values)
          _OptionTile(
            tileKey: ValueKey('theme-option-${mode.name}'),
            icon: switch (mode) {
              ThemeMode.light => Icons.light_mode_outlined,
              ThemeMode.dark => Icons.dark_mode_outlined,
              ThemeMode.system => Icons.settings_brightness_outlined,
            },
            label: _themeLabel(context, mode),
            isSelected: preferences.themeMode == mode,
            onTap: () {
              unawaited(cubit.setThemeMode(mode));
              Navigator.of(context).pop();
            },
          ),
      ],
    );
  }

  String _themeLabel(BuildContext context, ThemeMode mode) {
    final localization = context.localization;
    return switch (mode) {
      ThemeMode.light => localization.theme_light,
      ThemeMode.dark => localization.theme_dark,
      ThemeMode.system => localization.theme_system,
    };
  }
}

/// Destructive entry: asks for confirmation first, then runs
/// [onDeleteAccount]. The callback returns whether the account was
/// actually deleted; navigation/feedback is the caller's job.
class DeleteAccountTile extends StatefulWidget {
  const DeleteAccountTile({super.key, required this.onDeleteAccount});

  final Future<bool> Function() onDeleteAccount;

  @override
  State<DeleteAccountTile> createState() => _DeleteAccountTileState();
}

class _DeleteAccountTileState extends State<DeleteAccountTile> {
  bool _isDeleting = false;

  Future<void> _confirmAndDelete() async {
    final localization = context.localization;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(localization.delete_account),
        content: Text(localization.delete_account_confirmation),
        actions: [
          TextButton(
            key: const ValueKey('delete-account-cancel'),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(localization.cancel),
          ),
          TextButton(
            key: const ValueKey('delete-account-confirm'),
            style: TextButton.styleFrom(
              foregroundColor: dialogContext.colors.error,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(localization.delete_account),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _isDeleting = true);
    try {
      await widget.onDeleteAccount();
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      color: colors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: colors.border),
      ),
      child: ListTile(
        key: const ValueKey('delete-account-tile'),
        leading: Icon(Icons.delete_outline_rounded, color: colors.error),
        title: Text(
          context.localization.delete_account,
          style: context.textStyles.bodyLarge.copyWith(
            color: colors.error,
            fontWeight: FontWeight.w700,
          ),
        ),
        trailing: _isDeleting
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : null,
        onTap: _isDeleting ? null : _confirmAndDelete,
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.tileKey,
    required this.icon,
    required this.title,
    required this.trailingLabel,
    required this.onTap,
  });

  final Key tileKey;
  final IconData icon;
  final String title;
  final String trailingLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      color: colors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: colors.border),
      ),
      child: ListTile(
        key: tileKey,
        leading: Icon(icon, color: colors.primary),
        title: Text(
          title,
          style: context.textStyles.bodyLarge.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              trailingLabel,
              style: context.textStyles.bodyMedium.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            Gaps.w4,
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: colors.onSurfaceVariant,
            ),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.tileKey,
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final Key tileKey;
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ListTile(
      key: tileKey,
      leading: Icon(
        icon,
        color: isSelected ? colors.primary : colors.onSurfaceVariant,
      ),
      title: Text(
        label,
        style: context.textStyles.bodyLarge.copyWith(
          fontWeight: isSelected ? FontWeight.w800 : FontWeight.w400,
          color: isSelected ? colors.primary : colors.onSurface,
        ),
      ),
      trailing: isSelected
          ? Icon(Icons.check_circle_rounded, color: colors.primary)
          : null,
      onTap: onTap,
    );
  }
}

void _showOptionsSheet(
  BuildContext context, {
  required String title,
  required List<Widget> children,
}) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          AppSpacing.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: sheetContext.textStyles.titleMedium),
            Gaps.h8,
            ...children,
          ],
        ),
      ),
    ),
  );
}

/// Push notifications opt-in. Turning it on requests the
/// system permission and registers the FCM token on the user
/// document; turning it off unregisters the token. The choice
/// is persisted by [PushNotificationService]. When DI is not
/// set up (bare widget tests) the tile renders disabled-off.
class PushNotificationsTile extends StatefulWidget {
  const PushNotificationsTile({super.key, this.pushService});

  final PushNotificationService? pushService;

  @override
  State<PushNotificationsTile> createState() =>
      _PushNotificationsTileState();
}

class _PushNotificationsTileState extends State<PushNotificationsTile> {
  bool _isBusy = false;

  PushNotificationService? get _push =>
      widget.pushService ??
      (getIt.isRegistered<PushNotificationService>()
          ? getIt<PushNotificationService>()
          : null);

  Future<void> _onChanged(bool enabled) async {
    final push = _push;
    if (push == null || _isBusy) return;
    setState(() => _isBusy = true);
    try {
      if (enabled) {
        final granted = await push.requestPermissionAndRegister();
        await push.setEnabled(granted);
        if (!mounted) return;
        context.showSnackBar(
          granted
              ? context.localization.notifications_enabled
              : context.localization.notification_permission_denied,
        );
      } else {
        await push.setEnabled(false);
        await push.unregister();
        if (!mounted) return;
        context.showSnackBar(
          context.localization.notifications_disabled,
        );
      }
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final localization = context.localization;
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      color: colors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: colors.border),
      ),
      child: SwitchListTile(
        key: const ValueKey('push-notifications-tile'),
        secondary: Icon(
          Icons.notifications_outlined,
          color: colors.primary,
        ),
        title: Text(
          localization.push_notifications,
          style: context.textStyles.bodyLarge.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text(
          localization.push_notifications_subtitle,
          style: context.textStyles.bodySmall.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        value: _push?.isEnabled ?? false,
        onChanged: _isBusy ? null : (value) => unawaited(_onChanged(value)),
      ),
    );
  }
}
