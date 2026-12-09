/// Build-time configuration supplied with `--dart-define`.
///
/// Nothing here is read from a bundled `.env` file: values are injected by
/// CI from GitHub secrets (or by the developer's local run configuration),
/// so no credential is committed to the repository or shipped as an asset.
///
/// Note: a value compiled into a client app can still be extracted from
/// the binary. The PayPal secret therefore belongs on a server in the
/// long term; until then it must be a rotated, sandbox-scoped credential
/// that is never committed.
abstract final class AppConfig {
  /// Google Sign-In iOS client id (`--dart-define=IOS_CLIENT_ID=...`).
  static const String iosClientId = String.fromEnvironment('IOS_CLIENT_ID');

  /// Google Sign-In web/server client id (`--dart-define=WEB_CLIENT_ID=...`).
  static const String webClientId = String.fromEnvironment('WEB_CLIENT_ID');

  /// PayPal client id (`--dart-define=PAYPAL_CLIENT_ID=...`).
  static const String paypalClientId =
      String.fromEnvironment('PAYPAL_CLIENT_ID');

  /// PayPal secret key (`--dart-define=PAYPAL_SECRET_KEY=...`).
  static const String paypalSecretKey =
      String.fromEnvironment('PAYPAL_SECRET_KEY');

  /// Whether PayPal checkout can be opened with the injected credentials.
  static bool get hasPaypalCredentials =>
      paypalClientId.isNotEmpty && paypalSecretKey.isNotEmpty;
}
