import 'dart:async';

import 'package:fakahani/core/remote_config/app_gate.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';

/// Fetches Remote Config in the background and publishes the
/// gate decision. Startup is never blocked: defaults are in
/// code, the fetch has a short timeout, and any failure
/// (offline, no console parameters, Firebase not ready)
/// leaves the app fully usable.
class RemoteConfigService {
  RemoteConfigService._();

  /// Current config + decision; starts at the safe defaults.
  static final ValueNotifier<AppRemoteConfig> config =
      ValueNotifier<AppRemoteConfig>(const AppRemoteConfig());

  static AppGateDecision get decision =>
      appGateDecision(config: config.value);

  /// Fire-and-forget from main() after Firebase init.
  static Future<void> initialize() async {
    try {
      final FirebaseRemoteConfig remoteConfig =
          FirebaseRemoteConfig.instance;
      await remoteConfig.setDefaults(remoteConfigDefaults);
      await remoteConfig.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 10),
          minimumFetchInterval: const Duration(hours: 1),
        ),
      );
      await remoteConfig.fetchAndActivate().timeout(
        const Duration(seconds: 12),
      );
      config.value = AppRemoteConfig.fromValues(<String, Object?>{
        RemoteConfigKeys.latestVersion: remoteConfig.getString(
          RemoteConfigKeys.latestVersion,
        ),
        RemoteConfigKeys.minSupportedVersion: remoteConfig.getString(
          RemoteConfigKeys.minSupportedVersion,
        ),
        RemoteConfigKeys.forceUpdate: remoteConfig.getBool(
          RemoteConfigKeys.forceUpdate,
        ),
        RemoteConfigKeys.maintenanceMode: remoteConfig.getBool(
          RemoteConfigKeys.maintenanceMode,
        ),
        RemoteConfigKeys.maintenanceMessageAr: remoteConfig.getString(
          RemoteConfigKeys.maintenanceMessageAr,
        ),
        RemoteConfigKeys.maintenanceMessageEn: remoteConfig.getString(
          RemoteConfigKeys.maintenanceMessageEn,
        ),
        RemoteConfigKeys.minOrderEgp: remoteConfig.getDouble(
          RemoteConfigKeys.minOrderEgp,
        ),
      });
    } catch (_) {
      // Offline / not configured: defaults keep the app open.
    }
  }
}
