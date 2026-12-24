import 'package:flutter_test/flutter_test.dart';
import 'package:shop_galla/core/voice/speech_engine.dart';

void main() {
  final auto = speechLocales('auto');

  test('Android 13+: offline only when the language is installed', () {
    // Urdu online only, English on the phone: still Urdu, and online.
    var r = pickSpeechLocale(
      auto,
      supported: ['ur_PK', 'hi_IN', 'en_US'],
      onDevice: ['en-US'],
    );
    expect((r.localeId, r.offline), ('ur-PK', false));

    // Another variant of the same language on the phone is used.
    r = pickSpeechLocale(
      speechLocales('ur'),
      supported: ['ur_PK', 'ur_IN'],
      onDevice: ['ur-IN'],
    );
    expect((r.localeId, r.offline), ('ur-IN', true));

    r = pickSpeechLocale(
      speechLocales('hi'),
      supported: ['hi_IN', 'en_US'],
      onDevice: ['en-US'],
    );
    expect((r.localeId, r.offline), ('hi-IN', false));

    r = pickSpeechLocale(
      auto,
      supported: ['ur_PK', 'hi_IN'],
      onDevice: ['hi-IN', 'ur-PK'],
    );
    expect((r.localeId, r.offline), ('ur-PK', true));
  });

  test('older phones: the supported list is the guess', () {
    final r = pickSpeechLocale(auto, supported: ['hi_IN']);
    expect((r.localeId, r.offline), ('hi-IN', true));
    final none = pickSpeechLocale(speechLocales('ur'), supported: ['en_US']);
    expect((none.localeId, none.offline), ('ur-PK', false));
  });
}
