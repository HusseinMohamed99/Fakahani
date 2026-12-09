import 'dart:async';

import 'package:fakahani/core/di/dependency_injection.dart';
import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/navigation_extension.dart';
import 'package:fakahani/core/helpers/functions/get_user.dart';
import 'package:fakahani/core/routing/routes.dart';
import 'package:fakahani/features/admin/domain/admin_gate.dart';
import 'package:fakahani/features/admin/domain/admin_repo.dart';
import 'package:fakahani/features/auth/domain/entities/user_entity.dart';
import 'package:flutter/material.dart';

/// Profile/settings entry to the admin area, visible ONLY to
/// admins: it renders nothing until access is confirmed
/// (cached `isAdmin` flag / allowlist first, then the user
/// document re-check), so regular customers never see it.
class AdminSettingsTile extends StatefulWidget {
  const AdminSettingsTile({super.key});

  @override
  State<AdminSettingsTile> createState() => _AdminSettingsTileState();
}

class _AdminSettingsTileState extends State<AdminSettingsTile> {
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    unawaited(_check());
  }

  Future<void> _check() async {
    final UserEntity? user = tryGetUser();
    if (user == null) return;
    // Instant local signal; the document re-check below can
    // still hide it again if the flag was revoked.
    final bool local = isAdminUser(
      documentReadable: false,
      cachedIsAdmin: user.isAdmin,
      uid: user.uId,
      email: user.email,
    );
    if (local && mounted) setState(() => _visible = true);
    if (!getIt.isRegistered<AdminRepo>()) return;
    final bool confirmed = await getIt<AdminRepo>().checkIsAdmin(
      userId: user.uId,
      email: user.email,
      cachedIsAdmin: user.isAdmin,
    );
    if (mounted) setState(() => _visible = confirmed);
  }

  @override
  Widget build(BuildContext context) {
    if (!_visible) return const SizedBox.shrink();
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(
          Icons.admin_panel_settings,
          color: Theme.of(context).colorScheme.primary,
        ),
        title: Text(context.localization.admin_title),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: () => context.pushNamed(Routes.adminView),
      ),
    );
  }
}
