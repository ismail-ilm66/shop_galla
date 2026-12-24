import 'package:shop_galla/features/backup/domain/backup.dart';

/// Google Drive in memory.
class FakeCloudStore implements CloudBackupStore {
  FakeCloudStore({this.available = true, this.email = 'shop@example.com'});

  @override
  bool available;
  String email;
  String? signedIn;
  bool failDownload = false;
  final stored = <(CloudBackup, List<int>)>[];
  int connects = 0;

  @override
  Future<String?> signedInAccount() async => signedIn;

  @override
  Future<String> connect() async {
    connects++;
    return signedIn = email;
  }

  @override
  Future<void> disconnect() async => signedIn = null;

  @override
  Future<void> upload(BackupFile file, {bool interactive = true}) async {
    if (signedIn == null) {
      if (!interactive) throw StateError('not connected');
      await connect();
    }
    stored.insert(0, (
      CloudBackup(
        id: '${stored.length + 1}',
        name: file.name,
        createdAt: file.manifest.createdAt,
        size: file.bytes.length,
        entries: file.manifest.entries,
      ),
      file.bytes,
    ));
  }

  @override
  Future<List<CloudBackup>> list({bool interactive = true}) async => [
    for (final (b, _) in stored) b,
  ];

  @override
  Future<List<int>> download(CloudBackup backup) async {
    if (failDownload) throw StateError('offline');
    return stored.firstWhere((s) => s.$1.id == backup.id).$2;
  }

  @override
  Future<void> prune(int keep, {bool interactive = true}) async {
    if (stored.length > keep) stored.removeRange(keep, stored.length);
  }

  @override
  Future<void> deleteAll() async => stored.clear();
}
