import 'package:fakahani/core/config/app_config.dart';
import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/navigation_extension.dart';
import 'package:fakahani/core/helpers/functions/url_launcher.dart';
import 'package:fakahani/core/routing/routes.dart';
import 'package:fakahani/features/admin/presentation/views/widgets/admin_settings_tile.dart';
import 'package:fakahani/features/home/presentation/views/widgets/general_settings_widget.dart';
import 'package:fakahani/features/home/presentation/views/widgets/preferences_settings_widgets.dart';
import 'package:fakahani/gen/assets.gen.dart';
import 'package:flutter/material.dart';

/// General settings entries on the profile tab. Every entry here is
/// wired to a real destination or action: the old dead "payments"
/// entry and the commented-out language/theme switches are gone
/// (language and theme are real now, via AppPreferencesCubit).
/// Saved addresses are stored locally on this device.
List<Widget> generalSettingsList(BuildContext context) => [
  GeneralSettingsWidget(
    title: context.localization.personal_profile,
    leadingIcon: Assets.images.user,
    onPressed: () {
      context.pushNamed(Routes.profileView);
    },
  ),
  GeneralSettingsWidget(
    title: context.localization.my_orders,
    leadingIcon: Assets.images.box,
    onPressed: () {
      context.pushNamed(Routes.myOrderView);
    },
  ),
  GeneralSettingsWidget(
    title: context.localization.saved_addresses,
    leadingIcon: Assets.images.location,
    onPressed: () {
      context.pushNamed(Routes.savedAddressesView);
    },
  ),
  GeneralSettingsWidget(
    title: context.localization.favorites,
    leadingIcon: Assets.images.heart,
    onPressed: () {
      context.pushNamed(Routes.myWishlistView);
    },
  ),
  GeneralSettingsWidget(
    title: Localizations.localeOf(context).languageCode == 'ar'
        ? 'اشتراك فاكهة أسبوعي'
        : 'Weekly fruit subscription',
    leadingIcon: Assets.images.box,
    onPressed: () {
      context.pushNamed(Routes.subscriptionView);
    },
  ),
  GeneralSettingsWidget(
    title: context.localization.privacy_policy,
    leadingIcon: Assets.images.infoCircle,
    onPressed: () => urlLauncher(context, AppConfig.privacyPolicyUrl),
  ),
  const LanguageSettingsTile(),
  const PushNotificationsTile(),
  // Visible only to admins; renders nothing otherwise.
  const AdminSettingsTile(),
];
