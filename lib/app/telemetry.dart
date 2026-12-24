import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Crash reports (Crashlytics) and a few anonymous events (Analytics).
/// Off until a build carries the project's Firebase config
/// (android/app/google-services.json, see docs/SETUP.md); the app works
/// the same without it. No names, phones or amounts are ever sent.
abstract final class Telemetry {
  static bool _on = false;

  static bool get enabled => _on;

  static Future<void> init() async {
    try {
      await Firebase.initializeApp();
    } on Object catch (e) {
      final why = '$e'.split('\n').first;
      debugPrint('Galla: crash reports off (no Firebase config): $why');
      return;
    }
    _on = true;
    final crashlytics = FirebaseCrashlytics.instance;
    await crashlytics.setCrashlyticsCollectionEnabled(!kDebugMode);
    FlutterError.onError = crashlytics.recordFlutterFatalError;
    PlatformDispatcher.instance.onError = (error, stack) {
      unawaited(crashlytics.recordError(error, stack, fatal: true));
      return true;
    };
  }

  /// A named event with small, non-personal parameters.
  static void event(String name, [Map<String, Object>? params]) {
    if (!_on) return;
    unawaited(
      FirebaseAnalytics.instance
          .logEvent(name: name, parameters: params)
          .catchError((Object _) {}),
    );
  }

  /// A handled error worth knowing about (a failed backup, say).
  static void error(Object error, StackTrace? stack, {String? reason}) {
    if (!_on) return;
    unawaited(
      FirebaseCrashlytics.instance
          .recordError(error, stack, reason: reason)
          .catchError((Object _) {}),
    );
  }
}
