import 'dart:async';

import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/remote_config/app_gate.dart';
import 'package:fakahani/core/remote_config/remote_config_service.dart';
import 'package:flutter/material.dart';

/// Wraps the app: when Remote Config says force-update or
/// maintenance, a full-screen honest message replaces the
/// UI; otherwise the child shows untouched. With defaults
/// (or offline) this never blocks anyone.
class AppGateView extends StatelessWidget {
  const AppGateView({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppRemoteConfig>(
      valueListenable: RemoteConfigService.config,
      builder: (BuildContext context, AppRemoteConfig config, Widget? _) {
        final AppGateDecision decision = appGateDecision(config: config);
        if (decision == AppGateDecision.none) return child;
        final bool isArabic =
            Localizations.localeOf(context).languageCode == 'ar';
        final String maintenanceMessage = config.maintenanceMessage(
          isArabic: isArabic,
        );
        final bool maintenance = decision == AppGateDecision.maintenance;
        return Scaffold(
          body: SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      maintenance
                          ? Icons.construction
                          : Icons.system_update,
                      size: 64,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      maintenance
                          ? context.localization.gate_maintenance_title
                          : context.localization.gate_force_update_title,
                      style: Theme.of(context).textTheme.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      maintenance && maintenanceMessage.isNotEmpty
                          ? maintenanceMessage
                          : maintenance
                          ? context.localization.gate_maintenance_message
                          : context.localization.gate_force_update_message,
                      style: Theme.of(context).textTheme.bodyLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: () =>
                          unawaited(RemoteConfigService.initialize()),
                      child: Text(context.localization.gate_retry),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
