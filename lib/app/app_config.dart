/// Build-time settings (see docs/SETUP.md). Nothing here is secret.
abstract final class AppConfig {
  static const packageName = 'com.swtnoa.galla';

  static const storeLink =
      'https://play.google.com/store/apps/details?id=$packageName';

  /// Where Send feedback goes: `--dart-define=GALLA_FEEDBACK_EMAIL=...`.
  /// Empty: feedback opens the share sheet (email, WhatsApp…).
  static const feedbackEmail = String.fromEnvironment('GALLA_FEEDBACK_EMAIL');
}
