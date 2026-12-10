/// Pure Remote Config gate logic (Phase 4 PR4): version
/// comparison, defaults parsing and the force-update /
/// maintenance decision. No Firebase code here, so every
/// rule is unit-testable and the app never depends on the
/// network to start.

/// The running app version. There is no package-info
/// dependency, so this named constant mirrors `version:`
/// in pubspec.yaml (currently 1.0.3+3) and MUST be bumped
/// together with it on every release.
const String appVersion = '1.0.3';

/// Remote Config parameter names, exactly as they must be
/// created in the Firebase console.
abstract final class RemoteConfigKeys {
  static const String latestVersion = 'latest_version';
  static const String minSupportedVersion = 'min_supported_version';
  static const String forceUpdate = 'force_update';
  static const String maintenanceMode = 'maintenance_mode';
  static const String maintenanceMessageAr = 'maintenance_message_ar';
  static const String maintenanceMessageEn = 'maintenance_message_en';
  static const String minOrderEgp = 'min_order_egp';
}

/// In-code defaults: with no console parameters (or fully
/// offline) the app runs normally and never blocks.
const Map<String, Object> remoteConfigDefaults = <String, Object>{
  RemoteConfigKeys.latestVersion: appVersion,
  RemoteConfigKeys.minSupportedVersion: appVersion,
  RemoteConfigKeys.forceUpdate: false,
  RemoteConfigKeys.maintenanceMode: false,
  RemoteConfigKeys.maintenanceMessageAr: '',
  RemoteConfigKeys.maintenanceMessageEn: '',
  // 0 = no minimum order. The owner sets a real value in
  // the console only when the shop actually has one;
  // the app never invents a minimum.
  RemoteConfigKeys.minOrderEgp: 0,
};

/// Parsed Remote Config values.
class AppRemoteConfig {
  const AppRemoteConfig({
    this.latestVersion = appVersion,
    this.minSupportedVersion = appVersion,
    this.forceUpdate = false,
    this.maintenanceMode = false,
    this.maintenanceMessageAr = '',
    this.maintenanceMessageEn = '',
    this.minOrderEgp = 0,
  });

  /// Tolerant parsing from raw parameter values (strings,
  /// bools or numbers as the console/SDK may deliver them).
  /// Anything unrecognized falls back to the safe default.
  factory AppRemoteConfig.fromValues(Map<String, Object?> values) {
    String stringValue(String key, String fallback) {
      final Object? raw = values[key];
      final String text = raw?.toString().trim() ?? '';
      return text.isEmpty ? fallback : text;
    }

    double minOrderValue() {
      final Object? raw = values[RemoteConfigKeys.minOrderEgp];
      final double parsed = raw is num
          ? raw.toDouble()
          : double.tryParse(raw?.toString().trim() ?? '') ?? 0;
      return parsed > 0 ? parsed : 0;
    }

    bool boolValue(String key) {
      final Object? raw = values[key];
      if (raw is bool) return raw;
      if (raw is num) return raw != 0;
      final String text = raw?.toString().trim().toLowerCase() ?? '';
      return text == 'true' || text == '1' || text == 'yes';
    }

    return AppRemoteConfig(
      latestVersion: stringValue(
        RemoteConfigKeys.latestVersion,
        appVersion,
      ),
      minSupportedVersion: stringValue(
        RemoteConfigKeys.minSupportedVersion,
        appVersion,
      ),
      forceUpdate: boolValue(RemoteConfigKeys.forceUpdate),
      maintenanceMode: boolValue(RemoteConfigKeys.maintenanceMode),
      maintenanceMessageAr: stringValue(
        RemoteConfigKeys.maintenanceMessageAr,
        '',
      ),
      maintenanceMessageEn: stringValue(
        RemoteConfigKeys.maintenanceMessageEn,
        '',
      ),
      minOrderEgp: minOrderValue(),
    );
  }

  final String latestVersion;
  final String minSupportedVersion;
  final bool forceUpdate;
  final bool maintenanceMode;
  final String maintenanceMessageAr;
  final String maintenanceMessageEn;

  /// Minimum order subtotal in EGP from Remote Config
  /// `min_order_egp`; 0 (the default) means no minimum.
  final double minOrderEgp;

  String maintenanceMessage({required bool isArabic}) {
    final String primary =
        isArabic ? maintenanceMessageAr : maintenanceMessageEn;
    final String secondary =
        isArabic ? maintenanceMessageEn : maintenanceMessageAr;
    return primary.trim().isNotEmpty ? primary.trim() : secondary.trim();
  }
}

enum AppGateDecision { none, forceUpdate, maintenance }

/// Compares dotted numeric versions (`1.2.3`, build suffix
/// `+4` and pre-release `-beta` ignored, missing segments
/// read as 0, non-numeric segments as 0). Returns a
/// negative number when [a] is older than [b], 0 when equal,
/// positive when [a] is newer.
int compareVersions(String a, String b) {
  List<int> segments(String version) {
    final String core = version.trim().split('+').first.split('-').first;
    if (core.isEmpty) return const <int>[0];
    return core
        .split('.')
        .map((String part) => int.tryParse(part.trim()) ?? 0)
        .toList();
  }

  final List<int> left = segments(a);
  final List<int> right = segments(b);
  final int length = left.length > right.length ? left.length : right.length;
  for (int i = 0; i < length; i++) {
    final int l = i < left.length ? left[i] : 0;
    final int r = i < right.length ? right[i] : 0;
    if (l != r) return l < r ? -1 : 1;
  }
  return 0;
}

/// The gate decision for [currentVersion] under [config].
/// Maintenance wins over force-update (the store may have
/// nothing newer while the backend is down). Force-update
/// applies when the flag is on and a newer latest version
/// exists, or when the running version is below the minimum
/// supported version regardless of the flag.
AppGateDecision appGateDecision({
  required AppRemoteConfig config,
  String currentVersion = appVersion,
}) {
  if (config.maintenanceMode) return AppGateDecision.maintenance;
  final bool belowMinimum =
      compareVersions(currentVersion, config.minSupportedVersion) < 0;
  if (belowMinimum) return AppGateDecision.forceUpdate;
  final bool newerAvailable =
      compareVersions(currentVersion, config.latestVersion) < 0;
  if (config.forceUpdate && newerAvailable) {
    return AppGateDecision.forceUpdate;
  }
  return AppGateDecision.none;
}
