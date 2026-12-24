/// Build-time settings (see docs/SETUP.md). Nothing here is secret.
abstract final class AppConfig {
  static const packageName = 'com.swtnoa.shopgalla';

  static const storeLink =
      'https://play.google.com/store/apps/details?id=$packageName';

  /// Where Send feedback goes: `--dart-define=GALLA_FEEDBACK_EMAIL=...`.
  /// Empty: feedback opens the share sheet (email, WhatsApp…).
  static const feedbackEmail = String.fromEnvironment('GALLA_FEEDBACK_EMAIL');

  /// Google Cloud OAuth client of type "Web application", for Drive
  /// backup sign-in on Android. Empty turns Drive backup off (the Backup
  /// screen says so) — see docs/SETUP.md.
  static const googleServerClientId = String.fromEnvironment(
    'GALLA_GOOGLE_SERVER_CLIENT_ID',
  );
}
