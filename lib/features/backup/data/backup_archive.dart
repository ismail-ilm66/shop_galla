import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart' as hash;

import '../domain/backup.dart';

/// What's inside a backup once opened and verified.
typedef BackupContents = ({
  BackupManifest manifest,
  List<int> database,

  /// Path under the app folder (`photos/…`, `brand/…`) → bytes.
  Map<String, List<int>> files,
});

/// The `.galla` file: a ZIP with `manifest.json`, `data.db` and
/// `files/<path>` (bill photos, the payment QR). Every file's SHA-256 is in
/// the manifest, so a damaged download is caught before restoring.
///
/// Pure Dart with no I/O, so it runs in a background isolate.
abstract final class BackupArchive {
  static const manifestName = 'manifest.json';
  static const databaseName = 'data.db';
  static const filesFolder = 'files';

  static String sha256(List<int> bytes) =>
      hash.sha256.convert(bytes).toString();

  static List<int> pack({
    required BackupManifest manifest,
    required List<int> database,
    required Map<String, List<int>> files,
  }) {
    final inner = <String, List<int>>{
      databaseName: database,
      for (final MapEntry(key: path, value: bytes) in files.entries)
        '$filesFolder/$path': bytes,
    };
    final m = manifest.withFiles({
      for (final e in inner.entries) e.key: sha256(e.value),
    });
    final zip = Archive();
    for (final MapEntry(key: name, value: bytes) in inner.entries) {
      // Photos are JPEG already; storing them is faster.
      zip.addFile(
        name == databaseName
            ? ArchiveFile.bytes(name, bytes)
            : ArchiveFile.noCompress(name, bytes.length, bytes),
      );
    }
    zip.addFile(
      ArchiveFile.bytes(
        manifestName,
        utf8.encode(const JsonEncoder.withIndent('  ').convert(m.toJson())),
      ),
    );
    return ZipEncoder().encodeBytes(zip);
  }

  static BackupManifest manifestOf(List<int> bytes) => _manifest(_unzip(bytes));

  /// Opens [bytes] and checks every file against the manifest.
  static BackupContents unpack(List<int> bytes) {
    final zip = _unzip(bytes);
    final manifest = _manifest(zip);
    if (!manifest.files.containsKey(databaseName)) {
      throw const BackupFailure(BackupFailureKind.damaged, 'no database');
    }
    List<int>? database;
    final files = <String, List<int>>{};
    for (final MapEntry(key: path, value: expected) in manifest.files.entries) {
      final f = zip.findFile(path);
      if (f == null) {
        throw BackupFailure(BackupFailureKind.damaged, 'missing $path');
      }
      final content = f.content;
      if (sha256(content) != expected) {
        throw BackupFailure(BackupFailureKind.damaged, 'changed $path');
      }
      if (path == databaseName) {
        database = content;
        continue;
      }
      final rel = path.startsWith('$filesFolder/')
          ? path.substring(filesFolder.length + 1)
          : '';
      if (!safePath(rel)) {
        throw BackupFailure(BackupFailureKind.damaged, 'bad path $path');
      }
      files[rel] = content;
    }
    return (manifest: manifest, database: database!, files: files);
  }

  /// Only `photos/…` and `brand/…`, never anything that climbs out.
  static bool safePath(String rel) {
    final parts = rel.split('/');
    return parts.length >= 2 &&
        const {'photos', 'brand'}.contains(parts.first) &&
        !rel.contains('\\') &&
        parts.every((s) => s.isNotEmpty && s != '.' && s != '..');
  }

  static Archive _unzip(List<int> bytes) {
    try {
      return ZipDecoder().decodeBytes(bytes, verify: true);
    } on Object {
      throw const BackupFailure(BackupFailureKind.notABackup);
    }
  }

  static BackupManifest _manifest(Archive zip) {
    final f = zip.findFile(manifestName);
    if (f == null) throw const BackupFailure(BackupFailureKind.notABackup);
    try {
      return BackupManifest.fromJson(
        jsonDecode(utf8.decode(Uint8List.fromList(f.content))),
      );
    } on FormatException {
      throw const BackupFailure(BackupFailureKind.notABackup);
    }
  }
}
