import 'package:flutter/foundation.dart';

/// The description inside every Galla backup (`manifest.json`).
@immutable
class BackupManifest {
  const BackupManifest({
    required this.schemaVersion,
    required this.appVersion,
    required this.createdAt,
    required this.entries,
    required this.parties,
    required this.photos,
    this.files = const {},
  });

  /// Bumped only if the archive layout itself changes.
  static const formatVersion = 1;
  static const format = 'galla-backup';

  final int schemaVersion;
  final String appVersion;
  final DateTime createdAt;

  /// Live entries and parties, for the backups list and restore confirm.
  final int entries;
  final int parties;

  /// Bill photos were included.
  final bool photos;

  /// Archive path → SHA-256 of its bytes (`data.db`, `files/…`).
  final Map<String, String> files;

  BackupManifest withFiles(Map<String, String> files) => BackupManifest(
    schemaVersion: schemaVersion,
    appVersion: appVersion,
    createdAt: createdAt,
    entries: entries,
    parties: parties,
    photos: photos,
    files: files,
  );

  Map<String, Object?> toJson() => {
    'format': format,
    'format_version': formatVersion,
    'schema_version': schemaVersion,
    'app_version': appVersion,
    'created_at': createdAt.toUtc().toIso8601String(),
    'entries': entries,
    'parties': parties,
    'photos': photos,
    'files': files,
  };

  /// Throws [BackupFailure] when [json] isn't a Galla manifest.
  static BackupManifest fromJson(Object? json) {
    try {
      final m = json! as Map<String, Object?>;
      if (m['format'] != format) {
        throw const BackupFailure(BackupFailureKind.notABackup);
      }
      if ((m['format_version']! as int) > formatVersion) {
        throw const BackupFailure(BackupFailureKind.newerApp);
      }
      return BackupManifest(
        schemaVersion: m['schema_version']! as int,
        appVersion: m['app_version']! as String,
        createdAt: DateTime.parse(m['created_at']! as String),
        entries: m['entries']! as int,
        parties: m['parties']! as int,
        photos: m['photos']! as bool,
        files: (m['files']! as Map).cast<String, String>(),
      );
    } on BackupFailure {
      rethrow;
    } on Object {
      throw const BackupFailure(BackupFailureKind.notABackup);
    }
  }
}

enum BackupFailureKind {
  /// Not a Galla backup at all.
  notABackup,

  /// Made by a newer Galla (schema or archive format).
  newerApp,

  /// A file's SHA-256 doesn't match the manifest: damaged in transit.
  damaged,

  /// The database inside fails SQLite's checks.
  integrity,

  /// Copying the rows in failed (nothing was changed).
  conflict,
}

/// A backup or restore that couldn't complete. Restores fail before any
/// data on the phone has changed.
class BackupFailure implements Exception {
  const BackupFailure(this.kind, [this.detail = '']);

  final BackupFailureKind kind;
  final String detail;

  @override
  String toString() =>
      'BackupFailure($kind${detail.isEmpty ? '' : ': $detail'})';
}

/// A finished archive, ready to upload.
@immutable
class BackupFile {
  const BackupFile(this.name, this.bytes, this.manifest);

  static const extension = 'galla';

  final String name;
  final List<int> bytes;
  final BackupManifest manifest;
}

/// A backup in the user's Google Drive (the app's hidden folder).
@immutable
class CloudBackup {
  const CloudBackup({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.size,
    this.entries,
  });

  final String id;
  final String name;
  final DateTime createdAt;
  final int size;
  final int? entries;
}

/// The user's own Google Drive, `appDataFolder` only: Galla sees nothing
/// else and the files don't clutter their Drive. The only network access
/// in the app.
abstract interface class CloudBackupStore {
  /// False when this build has no Google sign-in configuration.
  bool get available;

  /// The signed-in account without showing any UI; null if none.
  Future<String?> signedInAccount();

  /// Asks the user to pick an account and allow Drive app data. Returns
  /// the email. Throws if cancelled or refused.
  Future<String> connect();

  Future<void> disconnect();

  /// [interactive] false (background jobs) fails instead of prompting.
  Future<void> upload(BackupFile file, {bool interactive = true});

  /// Newest first.
  Future<List<CloudBackup>> list({bool interactive = true});

  Future<List<int>> download(CloudBackup backup);

  /// Deletes all but the newest [keep].
  Future<void> prune(int keep, {bool interactive = true});

  /// Settings → Delete all data: every backup goes too.
  Future<void> deleteAll();
}
