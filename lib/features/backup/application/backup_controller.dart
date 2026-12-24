import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/prefs.dart';
import '../../../app/providers.dart';
import '../../../app/telemetry.dart';
import '../../../data/repositories/settings_repository.dart';
import '../data/backup_service.dart';
import '../data/google_drive_store.dart';
import '../domain/backup.dart';

final cloudBackupStoreProvider = Provider<CloudBackupStore>(
  (ref) => GoogleDriveStore(),
);

final backupServiceProvider = Provider<BackupService>(
  (ref) =>
      BackupService(ref.watch(databaseProvider), ref.watch(photoStoreProvider)),
);

/// Backup settings and the last good backup, from prefs.
@immutable
class BackupStatus {
  const BackupStatus(this._prefs);

  final AppPrefs _prefs;

  String? get account {
    final a = _prefs[PrefKeys.backupAccount];
    return a == null || a.isEmpty ? null : a;
  }

  bool get connected => account != null;

  /// On unless turned off.
  bool get auto => _prefs[PrefKeys.backupAuto] != 'false';
  bool get photos => _prefs[PrefKeys.backupPhotos] != 'false';
  bool get warn => _prefs[PrefKeys.backupWarn] != 'false';

  DateTime? get lastAt {
    final ms = int.tryParse(_prefs[PrefKeys.backupLastAt] ?? '');
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  int? get lastEntries =>
      int.tryParse(_prefs[PrefKeys.backupLastEntries] ?? '');
  int? get lastSize => int.tryParse(_prefs[PrefKeys.backupLastSize] ?? '');

  /// Whole days since the last backup (or since connecting, when none).
  int? daysWithout(DateTime now) {
    final last = lastAt;
    if (last == null) return null;
    return now.difference(last).inDays;
  }

  /// "Warn me if no backup for 3 days" applies now.
  bool overdue(DateTime now) {
    final days = daysWithout(now);
    return connected && warn && days != null && days >= warnAfterDays;
  }

  static const warnAfterDays = 3;
}

final backupStatusProvider = Provider<BackupStatus>(
  (ref) => BackupStatus(ref.watch(appPrefsProvider)),
);

/// The backups in Drive, newest first; empty when not connected.
final cloudBackupsProvider = FutureProvider.autoDispose<List<CloudBackup>>((
  ref,
) async {
  if (!ref.watch(backupStatusProvider.select((s) => s.connected))) {
    return const [];
  }
  return ref.watch(cloudBackupStoreProvider).list(interactive: false);
});

/// Saves a backup to Drive and notes it in [settings]. Used by Back up
/// now, the nightly job and the catch-up at app start.
Future<BackupFile> backUpTo(
  CloudBackupStore store,
  BackupService service,
  SettingsRepository settings, {
  required bool photos,
  bool interactive = true,
}) async {
  final file = await service.create(photos: photos);
  await store.upload(file, interactive: interactive);
  await settings.set(
    PrefKeys.backupLastAt,
    '${file.manifest.createdAt.millisecondsSinceEpoch}',
  );
  await settings.set(PrefKeys.backupLastEntries, '${file.manifest.entries}');
  await settings.set(PrefKeys.backupLastSize, '${file.bytes.length}');
  try {
    await store.prune(BackupService.keepInDrive, interactive: interactive);
  } on Object catch (e) {
    debugPrint('Galla: pruning old backups failed: $e');
  }
  return file;
}

/// The nightly backup: when connected, auto backup is on and the last one
/// is from before today's 9 PM run would be due (20 h). Safe to call any
/// number of times; never shows UI.
Future<bool> autoBackupIfDue(
  CloudBackupStore store,
  BackupService service,
  SettingsRepository settings, {
  DateTime? now,
}) async {
  final prefs = AppPrefs(await settings.all());
  final status = BackupStatus(prefs);
  if (!store.available || !status.connected || !status.auto) return false;
  final last = status.lastAt;
  final at = now ?? DateTime.now();
  if (last != null && at.difference(last) < const Duration(hours: 20)) {
    return false;
  }
  try {
    await backUpTo(
      store,
      service,
      settings,
      photos: status.photos,
      interactive: false,
    );
    return true;
  } on Object catch (e, st) {
    debugPrint('Galla: automatic backup failed: $e');
    Telemetry.error(e, st, reason: 'auto backup');
    return false;
  }
}

/// What a restore is doing now.
enum RestorePhase { downloading, checking, restoring }

/// Back up now, connect / disconnect, restore.
class BackupActions {
  BackupActions(this.ref);

  final Ref ref;

  CloudBackupStore get _store => ref.read(cloudBackupStoreProvider);
  AppPrefsNotifier get _prefs => ref.read(appPrefsProvider.notifier);

  /// Asks for a Google account. Returns the email.
  Future<String> connect() async {
    final email = await _store.connect();
    await _prefs.set(PrefKeys.backupAccount, email);
    return email;
  }

  Future<void> disconnect() async {
    try {
      await _store.disconnect();
    } on Object catch (e) {
      debugPrint('Galla: Google disconnect failed: $e');
    }
    await _prefs.set(PrefKeys.backupAccount, null);
  }

  Future<BackupFile> backUpNow() async {
    if (!ref.read(backupStatusProvider).connected) await connect();
    final file = await backUpTo(
      _store,
      ref.read(backupServiceProvider),
      ref.read(settingsRepositoryProvider),
      photos: ref.read(backupStatusProvider).photos,
    );
    ref.invalidate(cloudBackupsProvider);
    Telemetry.event('backup_done', {'photos': file.manifest.photos ? 1 : 0});
    return file;
  }

  /// Replaces this phone's data with [backup], then starts the app afresh.
  Future<BackupManifest> restore(
    CloudBackup backup, {
    void Function(RestorePhase)? onPhase,
  }) async {
    onPhase?.call(RestorePhase.downloading);
    final bytes = await _store.download(backup);
    onPhase?.call(RestorePhase.checking);
    final service = ref.read(backupServiceProvider);
    await service.inspect(bytes);
    onPhase?.call(RestorePhase.restoring);
    final manifest = await service.restore(bytes);
    final settings = ref.read(settingsRepositoryProvider);
    // A restored phone starts at Home, and counts this as its last backup.
    await settings.set(PrefKeys.onboarded, 'true');
    await settings.set(
      PrefKeys.backupLastAt,
      '${manifest.createdAt.millisecondsSinceEpoch}',
    );
    await settings.set(PrefKeys.backupLastEntries, '${manifest.entries}');
    Telemetry.event('restore_done');
    return manifest;
  }
}

final backupActionsProvider = Provider<BackupActions>(BackupActions.new);
