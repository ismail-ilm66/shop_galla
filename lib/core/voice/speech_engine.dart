import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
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

/// The language to listen in, and whether it works with no internet.
/// [wanted] is best first; the language is never swapped for another just
/// because that one is on the phone (English for an Urdu speaker would
/// get the numbers wrong), only for another variant of the same language.
/// [supported]: what the recognizer can do at all (online too).
/// [onDevice]: the languages installed on the phone, from Android 13 on;
/// null on older phones, where [supported] is the best guess there is.
SpeechReady pickSpeechLocale(
  List<String> wanted, {
  required List<String> supported,
  List<String>? onDevice,
}) {
  String norm(String id) => id.replaceAll('_', '-').toLowerCase();
  String language(String id) => norm(id).split('-').first;
  final can = {for (final id in supported) norm(id)};
  final pick = wanted.firstWhere(
    (id) => can.contains(norm(id)),
    orElse: () => wanted.first,
  );
  if (onDevice == null) {
    return SpeechReady(
      ok: true,
      localeId: pick,
      offline: can.contains(norm(pick)),
    );
  }
  final installed = {for (final id in onDevice) norm(id)};
  for (final id in wanted) {
    if (language(id) == language(pick) && installed.contains(norm(id))) {
      return SpeechReady(ok: true, localeId: id);
    }
  }
  return SpeechReady(ok: true, localeId: pick, offline: false);
}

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
    final supported = [for (final l in await _stt.locales()) l.localeId];
    List<String>? onDevice;
    try {
      onDevice = await _device.invokeListMethod<String>('speechOnDevice');
    } on Object {
      onDevice = null;
    }
    final ready = pickSpeechLocale(
      speechLocales(lang),
      supported: supported,
      onDevice: onDevice,
    );
    if (kDebugMode) {
      debugPrint(
        'Galla: speech ${ready.localeId} offline=${ready.offline} '
        '(on phone: $onDevice)',
      );
    }
    return ready;
  }

  static const _device = MethodChannel('galla/device');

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
