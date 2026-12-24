import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shop_galla/app/prefs.dart';
import 'package:shop_galla/core/domain/party_kind.dart';
import 'package:shop_galla/core/photos/photo_store.dart';
import 'package:shop_galla/data/repositories/settings_repository.dart';
import 'package:shop_galla/features/backup/application/backup_controller.dart';
import 'package:shop_galla/features/backup/data/backup_archive.dart';
import 'package:shop_galla/features/backup/data/backup_service.dart';
import 'package:shop_galla/features/backup/domain/backup.dart';

import '../helpers/fake_cloud.dart';
import '../helpers/harness.dart';

BackupManifest manifest() => BackupManifest(
  schemaVersion: 1,
  appVersion: '1.0.0+1',
  createdAt: DateTime.utc(2026, 12, 24, 16, 14),
  entries: 3,
  parties: 2,
  photos: true,
);

void main() {
  group('archive', () {
    test('round trip, with every file checked', () {
      final bytes = BackupArchive.pack(
        manifest: manifest(),
        database: utf8.encode('db'),
        files: {
          'photos/a.jpg': [1, 2, 3],
          'brand/qr.jpg': [4],
        },
      );
      final m = BackupArchive.manifestOf(bytes);
      expect(m.entries, 3);
      expect(m.files.keys, containsAll(['data.db', 'files/photos/a.jpg']));
      final c = BackupArchive.unpack(bytes);
      expect(utf8.decode(c.database), 'db');
      expect(c.files['photos/a.jpg'], [1, 2, 3]);
      expect(c.files['brand/qr.jpg'], [4]);
    });

    test('damaged, foreign and unsafe archives are refused', () {
      final good = BackupArchive.pack(
        manifest: manifest(),
        database: utf8.encode('db'),
        files: const {},
      );
      // Same manifest, different database.
      final zip = ZipDecoder().decodeBytes(good);
      final tampered = Archive()
        ..addFile(zip.findFile('manifest.json')!)
        ..addFile(ArchiveFile.bytes('data.db', utf8.encode('xx')));
      expect(
        () => BackupArchive.unpack(ZipEncoder().encodeBytes(tampered)),
        throwsA(
          isA<BackupFailure>().having(
            (f) => f.kind,
            'kind',
            BackupFailureKind.damaged,
          ),
        ),
      );
      expect(
        () => BackupArchive.unpack([1, 2, 3]),
        throwsA(
          isA<BackupFailure>().having(
            (f) => f.kind,
            'kind',
            BackupFailureKind.notABackup,
          ),
        ),
      );
      expect(BackupArchive.safePath('photos/a.jpg'), isTrue);
      expect(BackupArchive.safePath('photos/thumbs/a.jpg'), isTrue);
      expect(BackupArchive.safePath('photos/../../etc'), isFalse);
      expect(BackupArchive.safePath('data/galla.sqlite'), isFalse);
      expect(BackupArchive.safePath('photos'), isFalse);
    });
  });

  group('service', () {
    late Harness h;
    late Directory dir;
    late BackupService service;

    setUp(() async {
      h = await Harness.create();
      dir = await Directory.systemTemp.createTemp('backup_test');
      service = BackupService(
        h.db,
        PhotoStore(root: () async => dir),
        appVersion: () async => 'test',
      );
    });

    tearDown(() async {
      await h.db.close();
      await dir.delete(recursive: true);
    });

    Future<void> write(String rel, List<int> bytes) async {
      final f = File(p.join(dir.path, rel));
      await f.parent.create(recursive: true);
      await f.writeAsBytes(bytes);
    }

    Future<List<String>> names() async => [
      for (final p in await h.db.select(h.db.parties).get()) p.name,
    ];

    test('backup → changes → restore gives the backup back, '
        'keeping this phone\'s lock and Google account', () async {
      final settings = SettingsRepository(h.db);
      await h.shop.addParty(
        businessId: h.businessId,
        kind: PartyKind.customer,
        name: 'Imran Butt',
        openingBalance: 120000,
        openingDate: DateTime(2026, 12, 1),
      );
      await write('photos/bill.jpg', [9, 9, 9]);
      await write('photos/thumbs/bill.jpg', [9]);
      await write('brand/payment_qr_1.jpg', [7]);
      await settings.set(PrefKeys.lockPin, 'old-phone-hash');
      final file = await service.create(photos: true);
      expect(file.name, endsWith('.galla'));
      expect(file.manifest.parties, 1);
      expect(file.manifest.entries, 1);

      // After the backup: more data, other files, this phone's settings.
      await h.shop.addParty(
        businessId: h.businessId,
        kind: PartyKind.supplier,
        name: 'Ayan Marketing',
      );
      await File(p.join(dir.path, 'photos/bill.jpg')).delete();
      await write('photos/new.jpg', [1]);
      await settings.set(PrefKeys.country, 'IN');
      await settings.set(PrefKeys.lockPin, 'this-phone-hash');
      await settings.set(PrefKeys.backupAccount, 'shop@example.com');
      expect(await names(), hasLength(2));

      final m = await service.restore(file.bytes);
      expect(m.parties, 1);
      expect(await names(), ['Imran Butt']);
      expect((await h.db.select(h.db.entries).get()), hasLength(1));
      expect(await File(p.join(dir.path, 'photos/bill.jpg')).readAsBytes(), [
        9,
        9,
        9,
      ]);
      expect(File(p.join(dir.path, 'photos/new.jpg')).existsSync(), isFalse);
      expect(
        File(p.join(dir.path, 'brand/payment_qr_1.jpg')).existsSync(),
        isTrue,
      );
      final prefs = await settings.all();
      expect(prefs[PrefKeys.country], 'PK');
      expect(prefs[PrefKeys.lockPin], 'this-phone-hash');
      expect(prefs[PrefKeys.backupAccount], 'shop@example.com');
      expect(
        dir.listSync().map((e) => p.basename(e.path)),
        isNot(contains('.restore_incoming')),
      );
    });

    test('without bill photos, the photos on the phone stay', () async {
      await write('photos/bill.jpg', [1]);
      final file = await service.create(photos: false);
      expect(file.manifest.photos, isFalse);
      expect(
        BackupArchive.manifestOf(file.bytes).files.keys,
        isNot(contains('files/photos/bill.jpg')),
      );
      await write('photos/later.jpg', [2]);
      await service.restore(file.bytes);
      expect(File(p.join(dir.path, 'photos/later.jpg')).existsSync(), isTrue);
    });

    test('a damaged backup changes nothing', () async {
      await h.shop.addParty(
        businessId: h.businessId,
        kind: PartyKind.customer,
        name: 'Sana Bakery',
      );
      final file = await service.create(photos: true);
      final broken = [...file.bytes]..[file.bytes.length ~/ 2] ^= 0xFF;
      await h.shop.addParty(
        businessId: h.businessId,
        kind: PartyKind.customer,
        name: 'Imran Butt',
      );
      await expectLater(service.restore(broken), throwsA(isA<BackupFailure>()));
      expect(await names(), hasLength(2));
    });

    test(
      'nightly backup runs once a day, only when connected and on',
      () async {
        final store = FakeCloudStore();
        final settings = SettingsRepository(h.db);
        final now = DateTime(2026, 12, 24, 21);
        Future<bool> run(DateTime at) =>
            autoBackupIfDue(store, service, settings, now: at);

        expect(await run(now), isFalse); // not connected
        await store.connect();
        await settings.set(PrefKeys.backupAccount, store.email);
        expect(await run(now), isTrue);
        expect(store.stored, hasLength(1));
        final last = int.parse((await settings.get(PrefKeys.backupLastAt))!);
        expect(last, greaterThan(0));
        // The app opened 2 hours later: not again.
        final lastAt = DateTime.fromMillisecondsSinceEpoch(last);
        expect(await run(lastAt.add(const Duration(hours: 2))), isFalse);
        expect(await run(lastAt.add(const Duration(hours: 21))), isTrue);
        expect(store.stored, hasLength(2));
        await settings.set(PrefKeys.backupAuto, 'false');
        expect(await run(lastAt.add(const Duration(days: 3))), isFalse);
        // Old ones are pruned to the newest 10.
        await settings.set(PrefKeys.backupAuto, null);
        for (var i = 0; i < 12; i++) {
          await backUpTo(store, service, settings, photos: true);
        }
        expect(store.stored, hasLength(BackupService.keepInDrive));
      },
    );
  });
}
