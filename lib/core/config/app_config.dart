/// Build-time configuration supplied with `--dart-define`.
///
/// Nothing here is read from a bundled `.env` file: values are injected by
/// CI from GitHub secrets (or by the developer's local run configuration),
/// so no credential is committed to the repository or shipped as an asset.
///
/// Only non-secret identifiers (OAuth client ids) belong here. Payment
/// is cash on delivery, so the app holds no payment credentials at all.
abstract final class AppConfig {
  /// Canonical privacy policy (Fakahani identity page, ar/en/zh).
  static const String privacyPolicyUrl =
      'https://husseinmohamed99.github.io/privacy/fakahani/';

  /// Google Sign-In iOS client id (`--dart-define=IOS_CLIENT_ID=...`).
  static const String iosClientId = String.fromEnvironment(
    'IOS_CLIENT_ID',
    defaultValue:
        '990510477669-'
        'uj0t4n8012sutfsdt4rfeaig67nk3v05.apps.googleusercontent.com',
  );

  /// Google Sign-In web/server client id (`--dart-define=WEB_CLIENT_ID=...`).
  static const String webClientId = String.fromEnvironment(
    'WEB_CLIENT_ID',
    defaultValue:
        '990510477669-'
        '42lietn6iv96cjbpaluhookq1oqfv068.apps.googleusercontent.com',
  );
}
