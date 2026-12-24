import 'dart:io';
import 'dart:isolate';

import 'package:drift/native.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as p;

import '../../../app/prefs.dart';
import '../../../core/photos/photo_store.dart';
import '../../../data/db/app_database.dart';
import '../domain/backup.dart';
import 'backup_archive.dart';

/// Builds backups and restores them.
///
/// Restore never risks the data on the phone: the backup's database is
/// written to a temp file and checked on its own connection first; only
/// then is it attached and copied in, inside one transaction, so any
/// error rolls the whole restore back.
class BackupService {
  BackupService(
    this._db,
    this._photos, {
    DateTime Function()? now,
    Future<String> Function()? appVersion,
  }) : _now = now ?? DateTime.now,
       _appVersion = appVersion ?? _packageVersion;

  final AppDatabase _db;
  final PhotoStore _photos;
  final DateTime Function() _now;
  final Future<String> Function() _appVersion;

  /// Backups kept in Drive.
  static const keepInDrive = 10;

  /// App folders inside a backup. Bill photos are optional; the payment
  /// QR always goes.
  static const photoFolder = 'photos';
  static const brandFolder = 'brand';

  static Future<String> _packageVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      return '${info.version}+${info.buildNumber}';
    } on Object {
      return 'unknown';
    }
  }

  /// `galla-20261224-2114.galla`
  static String fileName(DateTime at) {
    String two(int n) => n.toString().padLeft(2, '0');
    return 'galla-${at.year}${two(at.month)}${two(at.day)}-'
        '${two(at.hour)}${two(at.minute)}.${BackupFile.extension}';
  }

  // ── Backup ────────────────────────────────────────────────────────────

  Future<BackupFile> create({required bool photos}) async {
    final tmp = await Directory.systemTemp.createTemp('galla_backup_');
    try {
      final snapshot = p.join(tmp.path, BackupArchive.databaseName);
      // A consistent, compact copy, even while the app keeps writing.
      await _db.customStatement('VACUUM INTO ?', [snapshot]);
      final database = await File(snapshot).readAsBytes();
      final files = await _appFiles(photos: photos);
      final manifest = BackupManifest(
        schemaVersion: _db.schemaVersion,
        appVersion: await _appVersion(),
        createdAt: _now().toUtc(),
        entries: await _count('entries'),
        parties: await _count('parties'),
        photos: photos,
      );
      final bytes = await _pack(manifest, database, files);
      return BackupFile(fileName(_now()), bytes, manifest);
    } finally {
      await tmp.delete(recursive: true);
    }
  }

  Future<Map<String, List<int>>> _appFiles({required bool photos}) async {
    final root = (await _photos.root).path;
    final out = <String, List<int>>{};
    for (final folder in [brandFolder, if (photos) photoFolder]) {
      final dir = Directory(p.join(root, folder));
      if (!await dir.exists()) continue;
      await for (final f in dir.list(recursive: true)) {
        if (f is! File) continue;
        final rel = p.split(p.relative(f.path, from: root)).join('/');
        if (BackupArchive.safePath(rel)) out[rel] = await f.readAsBytes();
      }
    }
    return out;
  }

  Future<int> _count(String table) async =>
      (await _db
              .customSelect(
                'SELECT COUNT(*) AS n FROM $table WHERE deleted_at IS NULL',
              )
              .getSingle())
          .read<int>('n');

  // ── Restore ───────────────────────────────────────────────────────────

  /// Just the manifest; throws [BackupFailure] when it isn't a backup.
  Future<BackupManifest> inspect(List<int> bytes) => _inspect(bytes);

  // Off the UI isolate. Static so the closures capture only their
  // arguments, never this service (whose database can't be sent).
  static Future<List<int>> _pack(
    BackupManifest manifest,
    List<int> database,
    Map<String, List<int>> files,
  ) => Isolate.run(
    () => BackupArchive.pack(
      manifest: manifest,
      database: database,
      files: files,
    ),
  );

  static Future<BackupManifest> _inspect(List<int> bytes) =>
      Isolate.run(() => BackupArchive.manifestOf(bytes));

  static Future<BackupContents> _unpack(List<int> bytes) =>
      Isolate.run(() => BackupArchive.unpack(bytes));

  /// Replaces the data on this phone with [bytes]. Throws [BackupFailure],
  /// always before anything here has changed.
  Future<BackupManifest> restore(List<int> bytes) async {
    final contents = await _unpack(bytes);
    final manifest = contents.manifest;
    if (manifest.schemaVersion > _db.schemaVersion) {
      throw const BackupFailure(BackupFailureKind.newerApp);
    }
    final tmp = await Directory.systemTemp.createTemp('galla_restore_');
    final root = (await _photos.root).path;
    final incoming = Directory(p.join(root, '.restore_incoming'));
    try {
      final staged = File(p.join(tmp.path, 'restore.db'));
      await staged.writeAsBytes(contents.database, flush: true);
      await _verify(staged);

      if (await incoming.exists()) await incoming.delete(recursive: true);
      for (final MapEntry(key: rel, value: data) in contents.files.entries) {
        final f = File(p.joinAll([incoming.path, ...rel.split('/')]));
        await f.parent.create(recursive: true);
        await f.writeAsBytes(data, flush: true);
      }

      await _db.customStatement('ATTACH DATABASE ? AS bk', [staged.path]);
      try {
        await _db.transaction(() async {
          await _db.customStatement('PRAGMA defer_foreign_keys = ON');
          await _replaceRows();
        });
      } on Object catch (e) {
        throw BackupFailure(BackupFailureKind.conflict, '$e');
      } finally {
        await _db.customStatement('DETACH DATABASE bk');
      }

      for (final folder in [brandFolder, if (manifest.photos) photoFolder]) {
        await _swapIn(
          Directory(p.join(incoming.path, folder)),
          Directory(p.join(root, folder)),
        );
      }
      _db.markTablesUpdated(_db.allTables);
      return manifest;
    } finally {
      if (await incoming.exists()) await incoming.delete(recursive: true);
      await tmp.delete(recursive: true);
    }
  }

  /// Opens the staged copy on its own connection: integrity and keys.
  static Future<void> _verify(File staged) async {
    final db = AppDatabase(NativeDatabase(staged));
    try {
      if (!await db.checkIntegrity()) {
        throw const BackupFailure(BackupFailureKind.integrity);
      }
      final broken = await db.customSelect('PRAGMA foreign_key_check').get();
      if (broken.isNotEmpty) {
        throw const BackupFailure(BackupFailureKind.integrity, 'foreign keys');
      }
      // Fold the WAL back in so the attached file is complete.
      await db.customStatement('PRAGMA wal_checkpoint(TRUNCATE)');
    } on BackupFailure {
      rethrow;
    } on Object catch (e) {
      throw BackupFailure(BackupFailureKind.integrity, '$e');
    } finally {
      await db.close();
    }
  }

  Future<List<String>> _columns(String schema, String table) async => [
    for (final r
        in await _db.customSelect('PRAGMA $schema.table_info($table)').get())
      r.read<String>('name'),
  ];

  Future<void> _replaceRows() async {
    final tables = [for (final t in _db.childrenFirst) t.actualTableName];
    final settings = _db.settings.actualTableName;
    final device = PrefKeys.deviceOnly.toList();
    final marks = List.filled(device.length, '?').join(', ');
    final keepMine = 'key NOT IN ($marks)';
    for (final t in tables) {
      await _db.customStatement(
        'DELETE FROM main.$t${t == settings ? ' WHERE $keepMine' : ''}',
        [if (t == settings) ...device],
      );
    }
    for (final t in tables.reversed) {
      final theirs = (await _columns('bk', t)).toSet();
      final cols = [
        for (final c in await _columns('main', t))
          if (theirs.contains(c)) c,
      ].join(', ');
      await _db.customStatement(
        'INSERT INTO main.$t ($cols) SELECT $cols FROM bk.$t'
        '${t == settings ? ' WHERE $keepMine' : ''}',
        [if (t == settings) ...device],
      );
    }
  }

  /// Puts [incoming] where [target] is (or just removes [target] when the
  /// backup had none of these files).
  static Future<void> _swapIn(Directory incoming, Directory target) async {
    final old = Directory('${target.path}.old');
    if (await old.exists()) await old.delete(recursive: true);
    if (await target.exists()) await target.rename(old.path);
    if (await incoming.exists()) await incoming.rename(target.path);
    if (await old.exists()) await old.delete(recursive: true);
  }
}
