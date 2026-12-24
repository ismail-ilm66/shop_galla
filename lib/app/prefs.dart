import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/l10n/l10n.dart';
import '../core/region/country.dart';
import '../data/db/app_database.dart';
import 'providers.dart';

/// Setting keys (stored in the `settings` table).
abstract final class PrefKeys {
  static const onboarded = 'onboarded';
  static const businessId = 'businessId';
  static const language = 'language';
  static const country = 'country';
  static const firstUseAt = 'firstUseAt';
  static const homeTipShown = 'homeTipShown';
  static const sounds = 'sounds';
  static const currency = 'currency';

  /// Daily reminder alert: on unless 'false'; time as "HH:MM".
  static const alertOn = 'alertOn';
  static const alertTime = 'alertTime';

  /// Notification permission was asked once (at the first reminder).
  static const notifAsked = 'notifAsked';

  /// Day ("YYYY-MM-DD") the low-stock to-do was marked done.
  static const lowStockSeen = 'lowStockSeen';

  /// Day the "Check expiry" to-do was marked done.
  static const expirySeen = 'expirySeen';

  /// Voice: language (auto / ur / hi / en), mic style ('tap' or hold),
  /// price check (on unless 'false'), and the one-time notice that the
  /// phone's recognizer works online.
  static const voiceLang = 'voiceLang';
  static const voiceMic = 'voiceMic';
  static const voicePriceCheck = 'voicePriceCheck';
  static const voiceOnlineNotice = 'voiceOnlineNotice';
  static const voiceBillTip = 'voiceBillTip';

  /// App lock: the PIN as a salted PBKDF2 hash (never the PIN; empty = off),
  /// fingerprint on, seconds away before it locks, wrong tries in a row
  /// and the pause after too many (ms since epoch).
  static const lockPin = 'lockPin';
  static const lockBiometric = 'lockBiometric';
  static const lockAfter = 'lockAfter';
  static const lockFailures = 'lockFailures';
  static const lockUntil = 'lockUntil';

  /// Backup: the Google account, nightly auto backup, include bill photos,
  /// warn after 3 days, and the last good backup (ms, entries, bytes).
  static const backupAccount = 'backupAccount';
  static const backupAuto = 'backupAuto';
  static const backupPhotos = 'backupPhotos';
  static const backupWarn = 'backupWarn';
  static const backupLastAt = 'backupLastAt';
  static const backupLastEntries = 'backupLastEntries';
  static const backupLastSize = 'backupLastSize';

  /// First run (ms) and the last in-app review request (ms), for the rate
  /// prompt rules (brief §12).
  static const firstOpenAt = 'firstOpenAt';
  static const reviewAskedAt = 'reviewAskedAt';

  /// The day the "No backup" to-do was ticked off in Reminders.
  static const backupSeen = 'backupSeen';

  /// Belong to this phone: a restore never takes another phone's (its app
  /// lock or Google account).
  static const deviceOnly = {
    lockPin,
    lockBiometric,
    lockAfter,
    lockFailures,
    lockUntil,
    backupAccount,
    backupAuto,
    backupPhotos,
    backupWarn,
    backupLastAt,
    backupLastEntries,
    backupLastSize,
    backupSeen,
  };
}

/// Typed, synchronous view of the settings table.
@immutable
class AppPrefs {
  const AppPrefs(this.raw);

  final Map<String, String> raw;

  bool get onboarded => raw[PrefKeys.onboarded] == 'true';
  int? get businessId => int.tryParse(raw[PrefKeys.businessId] ?? '');
  AppLanguage get language => AppLanguage.fromCode(raw[PrefKeys.language]);
  Country get country => Country.of(raw[PrefKeys.country] ?? 'PK');
  bool get hasCountry => raw[PrefKeys.country] != null;
  bool flag(String key) => raw[key] == 'true';
  bool get alertOn => raw[PrefKeys.alertOn] != 'false';

  /// Hour and minute of the daily alert (9:00 by default).
  (int, int) get alertTime {
    final p = (raw[PrefKeys.alertTime] ?? '').split(':');
    final h = p.length == 2 ? int.tryParse(p[0]) : null;
    final m = p.length == 2 ? int.tryParse(p[1]) : null;
    if (h == null || m == null || h > 23 || m > 59) return (9, 0);
    return (h, m);
  }

  String? operator [](String key) => raw[key];
}

/// Settings loaded before the first frame (overridden in bootstrap).
final initialPrefsProvider = Provider<Map<String, String>>((ref) => const {});

class AppPrefsNotifier extends Notifier<AppPrefs> {
  StreamSubscription<Map<String, String>>? _sub;

  @override
  AppPrefs build() {
    final repo = ref.watch(settingsRepositoryProvider);
    _sub = repo.watchAll().listen((m) => state = AppPrefs(m));
    ref.onDispose(() => _sub?.cancel());
    return AppPrefs(ref.read(initialPrefsProvider));
  }

  Future<void> set(String key, String? value) async {
    final next = Map<String, String>.of(state.raw);
    if (value == null) {
      next.remove(key);
    } else {
      next[key] = value;
    }
    state = AppPrefs(next);
    await ref.read(settingsRepositoryProvider).set(key, value);
  }

  Future<void> setFlag(String key, bool on) => set(key, on ? 'true' : 'false');
}

final appPrefsProvider = NotifierProvider<AppPrefsNotifier, AppPrefs>(
  AppPrefsNotifier.new,
);

/// The business the user is working in (Home switcher).
final currentBusinessProvider = StreamProvider<Business?>((ref) {
  final id = ref.watch(appPrefsProvider.select((p) => p.businessId));
  if (id == null) return Stream.value(null);
  final db = ref.watch(databaseProvider);
  return (db.select(
    db.businesses,
  )..where((b) => b.id.equals(id))).watchSingleOrNull();
});

/// Current business id; most screens are scoped by it.
final businessIdProvider = Provider<int>(
  (ref) => ref.watch(appPrefsProvider.select((p) => p.businessId)) ?? 0,
);
