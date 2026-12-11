import 'dart:async';

import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/navigation_extension.dart';
import 'package:fakahani/core/helpers/extensions/snack_bar_extension.dart';
import 'package:fakahani/core/helpers/functions/get_user.dart';
import 'package:fakahani/core/routing/routes.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/theming/app_text_styles.dart';
import 'package:fakahani/core/widgets/custom_cached_network_image.dart';
import 'package:fakahani/core/widgets/fakahani_icons.dart';
import 'package:fakahani/features/home/presentation/logic/home_cubit/home_cubit.dart';
import 'package:fakahani/features/home/presentation/views/widgets/general_settings_list_view.dart';
import 'package:fakahani/features/home/presentation/views/widgets/preferences_settings_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// My Account (redesign): plum identity header with avatar, name
/// and cash-on-delivery badge, colorful shortcut tiles (orders /
/// favorites / addresses / profile), then the grouped settings
/// list, help, delete-account and logout — all wired to the same
/// destinations/actions as before. Presentation only.
class ProfileViewBody extends StatelessWidget {
  const ProfileViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final localization = context.localization;
    final user = getUser();
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageHorizontal,
        AppSpacing.md,
        AppSpacing.pageHorizontal,
        AppSpacing.xl,
      ),
      children: [
        // Identity header.
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [Color(0xFF4A044E), Color(0xFFA21CAF)],
            ),
            borderRadius: BorderRadius.circular(AppRadius.xxl),
          ),
          child: Row(
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: colors.accent,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2.5),
                ),
                child: ClipOval(
                  child: CustomCachedNetworkImageWidget(
                    imageURL: user.image,
                    width: 68,
                    height: 68,
                    fit: BoxFit.cover,
                    borderRadius: BorderRadius.circular(34),
                  ),
                ),
              ),
              Gaps.w16,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.titleLarge.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      user.email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.bodyMedium.copyWith(
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                    Gaps.h8,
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
                        localization.cash_on_delivery,
                        style: context.textStyles.bodySmall.copyWith(
                          color: colors.onAccent,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Gaps.h16,
        // Shortcut tiles — one row, identity icons.
        Row(
          children: [
            _Shortcut(
              icon: FakahaniIconKind.orders,
              label: localization.my_orders,
              onTap: () => context.pushNamed(Routes.myOrderView),
            ),
            _Shortcut(
              icon: FakahaniIconKind.wishlist,
              label: localization.favorites,
              onTap: () => context.pushNamed(Routes.myWishlistView),
            ),
            _Shortcut(
              icon: FakahaniIconKind.location,
              label: localization.saved_addresses,
              onTap: () => context.pushNamed(Routes.savedAddressesView),
            ),
            _Shortcut(
              icon: FakahaniIconKind.profile,
              label: localization.personal_profile,
              onTap: () => context.pushNamed(Routes.profileView),
            ),
          ],
        ),
        Gaps.h20,
        Text(localization.general, style: context.textStyles.titleMedium),
        Gaps.h12,
        const _SettingsSliverHost(),
        Gaps.h8,
        Text(localization.help, style: context.textStyles.titleMedium),
        Gaps.h12,
        _AccountRow(
          icon: FakahaniIconKind.info,
          title: localization.about_us,
          onTap: () => context.pushNamed(Routes.aboutUsView),
        ),
        DeleteAccountTile(
          onDeleteAccount: () async {
            final homeCubit = context.read<HomeCubit>();
            final deleted = await homeCubit.deleteAccount();
            if (!context.mounted) return deleted;
            if (deleted) {
              unawaited(
                context.pushNamedAndRemoveUntil(
                  Routes.loginView,
                  predicate: (route) => false,
                ),
              );
            } else {
              context.showErrorSnackBar(
                context.localization.delete_account_failed,
              );
            }
            return deleted;
          },
        ),
        Gaps.h16,
        Material(
          color: colors.primaryContainer,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          child: InkWell(
            onTap: () {
              context.read<HomeCubit>().logout();
              context.pushReplacementNamed(Routes.loginView);
            },
            borderRadius: BorderRadius.circular(AppRadius.xl),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FakahaniIcon(
                    FakahaniIconKind.user,
                    size: 22,
                    color: colors.primary,
                  ),
                  Gaps.w8,
                  Text(
                    localization.logout,
                    style: context.textStyles.labelLarge.copyWith(
                      color: colors.primary,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Hosts the existing sliver-based settings list inside this
/// ListView without changing its entries or wiring.
class _SettingsSliverHost extends StatelessWidget {
  const _SettingsSliverHost();

  @override
  Widget build(BuildContext context) {
    return const CustomScrollView(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      slivers: [GeneralSettingListView()],
    );
  }
}

class _Shortcut extends StatelessWidget {
  const _Shortcut({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final FakahaniIconKind icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
        child: Material(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadius.xl),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              decoration: BoxDecoration(
                border: Border.all(color: colors.border),
                borderRadius: BorderRadius.circular(AppRadius.xl),
              ),
              child: Column(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: FakahaniIcon(icon, size: 24),
                  ),
                  Gaps.h4,
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: context.textStyles.bodySmall.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AccountRow extends StatelessWidget {
  const _AccountRow({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final FakahaniIconKind icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Material(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm + 2,
            ),
            decoration: BoxDecoration(
              border: Border.all(color: colors.border),
              borderRadius: BorderRadius.circular(AppRadius.xl),
            ),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  alignment: Alignment.center,
                  child: const FakahaniIcon(FakahaniIconKind.info, size: 24),
                ),
                Gaps.w12,
                Expanded(
                  child: Text(
                    title,
                    style: context.textStyles.labelLarge.copyWith(fontSize: 15),
                  ),
                ),
                Icon(
                  isArabic
                      ? Icons.chevron_left_rounded
                      : Icons.chevron_right_rounded,
                  color: colors.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
