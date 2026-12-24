import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Whether speech can be used, and how.
class SpeechReady {
  const SpeechReady({required this.ok, this.localeId, this.offline = true});

  /// False: no microphone permission or no recognizer on the phone.
  final bool ok;

  /// The language to listen in ("ur-PK").
  final String? localeId;

  /// The phone has this language on the device (no internet needed).
  final bool offline;
}

/// The phone's speech recognizer (brief §7.13.1 A). Microphone only while
/// listening; no audio is kept.
abstract class SpeechEngine {
  /// Asks for the microphone the first time. [lang]: auto, ur, hi or en.
  Future<SpeechReady> prepare(String lang);

  /// Listens until [stop] or a pause. [onText] gets the words so far, and
  /// the last call has `done: true`. [onLevel] is the loudness, 0–1.
  Future<void> start({
    required String localeId,
    required void Function(String text, bool done) onText,
    void Function(double level)? onLevel,
  });

  Future<void> stop();
  Future<void> cancel();
}

final speechEngineProvider = Provider<SpeechEngine>(
  (ref) => PhoneSpeechEngine(),
);

/// Languages to try, best first (spoken Urdu and Hindi numbers are the
/// same words).
List<String> speechLocales(String lang) => switch (lang) {
  'ur' => const ['ur-PK', 'ur-IN'],
  'hi' => const ['hi-IN'],
  'en' => const ['en-PK', 'en-IN', 'en-US', 'en-GB'],
  _ => const ['ur-PK', 'ur-IN', 'hi-IN', 'en-IN', 'en-US'],
};

class PhoneSpeechEngine implements SpeechEngine {
  final _stt = SpeechToText();
  void Function(String text, bool done)? _onText;
  bool _sentDone = false;
  String _last = '';

  @override
  Future<SpeechReady> prepare(String lang) async {
    final bool ok;
    try {
      ok = await _stt.initialize(
        onStatus: _status,
        onError: (e) {
          debugPrint('speech error ${e.errorMsg}');
          _finish();
        },
      );
    } on Object {
      return const SpeechReady(ok: false);
    }
    if (!ok) return const SpeechReady(ok: false);
    // The phone's list is the languages its recognizer has on the device.
    final have = {
      for (final l in await _stt.locales())
        l.localeId.replaceAll('_', '-').toLowerCase(),
    };
    final wanted = speechLocales(lang);
    for (final id in wanted) {
      if (have.contains(id.toLowerCase())) {
        return SpeechReady(ok: true, localeId: id);
      }
    }
    return SpeechReady(ok: true, localeId: wanted.first, offline: false);
  }

  void _status(String status) {
    if (status == SpeechToText.doneStatus ||
        status == SpeechToText.notListeningStatus) {
      _finish();
    }
  }

  void _finish() {
    if (_sentDone) return;
    _sentDone = true;
    _onText?.call(_last, true);
  }

  @override
  Future<void> start({
    required String localeId,
    required void Function(String text, bool done) onText,
    void Function(double level)? onLevel,
  }) async {
    _onText = onText;
    _sentDone = false;
    _last = '';
    await _stt.listen(
      onResult: (r) {
        _last = r.recognizedWords;
        if (r.finalResult) {
          _finish();
        } else {
          onText(_last, false);
        }
      },
      // Android gives about −2…10 dB.
      onSoundLevelChange: onLevel == null
          ? null
          : (db) => onLevel(((db + 2) / 12).clamp(0, 1).toDouble()),
      listenOptions: SpeechListenOptions(
        localeId: localeId,
        listenMode: ListenMode.dictation,
        pauseFor: const Duration(seconds: 3),
        listenFor: const Duration(seconds: 60),
        partialResults: true,
        cancelOnError: true,
      ),
    );
  }

  @override
  Future<void> stop() => _stt.stop();

  @override
  Future<void> cancel() async {
    _onText = null;
    await _stt.cancel();
  }
}
