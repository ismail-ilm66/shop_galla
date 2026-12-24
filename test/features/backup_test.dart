import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shop_galla/app/prefs.dart';
import 'package:shop_galla/app/providers.dart';
import 'package:shop_galla/app/router.dart';
import 'package:shop_galla/core/domain/party_kind.dart';
import 'package:shop_galla/core/photos/photo_store.dart';
import 'package:shop_galla/data/db/app_database.dart';
import 'package:shop_galla/data/repositories/settings_repository.dart';
import 'package:shop_galla/features/backup/application/backup_controller.dart';
import 'package:shop_galla/features/backup/data/backup_service.dart';

import '../helpers/fake_cloud.dart';
import '../helpers/harness.dart';

/// Real time for isolates and file work, until [done] (or 8 s).
Future<void> waitFor(WidgetTester tester, bool Function() done) async {
  for (var i = 0; i < 80 && !done(); i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();
  }
}

bool shown(Finder f) => f.evaluate().isNotEmpty;

typedef Setup = ({Harness h, FakeCloudStore store, Directory dir});

Future<Setup> open(
  WidgetTester tester, {
  FakeCloudStore? store,
  bool onboarded = true,
  Map<String, String> prefs = const {},
  Future<void> Function(Harness h, Directory dir)? before,
  String? at,
}) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final dir = (await tester.runAsync(
    () => Directory.systemTemp.createTemp('backup_ui'),
  ))!;
  addTearDown(() {
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  });
  final h = await Harness.pumpNew(tester, onboarded: onboarded);
  final cloud = store ?? FakeCloudStore();
  await h.run(tester, () async {
    for (final e in prefs.entries) {
      h.prefs[e.key] = e.value;
      await h.db
          .into(h.db.settings)
          .insert(SettingsCompanion.insert(key: e.key, value: e.value));
    }
    await before?.call(h, dir);
  });
  h.overrides
    ..add(cloudBackupStoreProvider.overrideWithValue(cloud))
    ..add(
      photoStoreProvider.overrideWithValue(PhotoStore(root: () async => dir)),
    );
  await h.start(tester);
  if (at != null) {
    final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
    unawaited(router.push(at));
    await tester.pumpAndSettle();
  }
  return (h: h, store: cloud, dir: dir);
}

Future<List<String>> partyNames(WidgetTester tester, Harness h) async => [
  for (final p in await h.run(tester, () => h.db.select(h.db.parties).get()))
    p.name,
];

void main() {
  testWidgets('a build without Google sign-in says so and stays offline', (
    tester,
  ) async {
    final s = await open(
      tester,
      store: FakeCloudStore(available: false),
      at: Routes.backupSettings,
    );
    expect(find.byKey(const Key('backupUnavailable')), findsOneWidget);
    final restore = tester.widget<ButtonStyleButton>(
      find.byKey(const Key('backupRestore')),
    );
    expect(restore.onPressed, isNull);
    await s.h.dispose(tester);
  });

  testWidgets('connect, back up now, settings, More shows the last backup', (
    tester,
  ) async {
    final s = await open(tester, at: Routes.backupSettings);
    expect(find.text('Connect Google account'), findsOneWidget);
    await tester.tap(find.byKey(const Key('backupConnect')));
    await waitFor(tester, () => shown(find.byKey(const Key('recentBackup0'))));
    expect(s.store.stored, hasLength(1));
    expect(find.textContaining('Backed up today'), findsOneWidget);
    expect(find.text('Google Drive · shop@example.com'), findsOneWidget);
    expect(find.text('Backed up to Google Drive'), findsOneWidget);

    await tester.tap(find.byKey(const Key('backupPhotos')));
    await Harness.settle(tester);
    final rows = await s.h.run(
      tester,
      () => s.h.db.select(s.h.db.settings).get(),
    );
    String? pref(String k) => rows.where((r) => r.key == k).firstOrNull?.value;
    expect(pref(PrefKeys.backupPhotos), 'false');
    expect(pref(PrefKeys.backupAccount), 'shop@example.com');
    expect(pref(PrefKeys.backupLastAt), isNotNull);

    await tester.pump(const Duration(seconds: 3));
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Last: Today'), findsOneWidget);
    await s.h.dispose(tester);
  });

  testWidgets('restore from backup replaces the data on the phone', (
    tester,
  ) async {
    final store = FakeCloudStore()..signedIn = 'shop@example.com';
    final s = await open(
      tester,
      store: store,
      prefs: {PrefKeys.backupAccount: 'shop@example.com'},
      before: (h, dir) async {
        await h.shop.addParty(
          businessId: h.businessId,
          kind: PartyKind.customer,
          name: 'Imran Butt',
        );
        await backUpTo(
          store,
          BackupService(h.db, PhotoStore(root: () async => dir)),
          SettingsRepository(h.db),
          photos: true,
        );
        // After the backup.
        await h.shop.addParty(
          businessId: h.businessId,
          kind: PartyKind.customer,
          name: 'Sana Bakery',
        );
      },
      at: Routes.backupSettings,
    );
    expect(await partyNames(tester, s.h), hasLength(2));
    await waitFor(tester, () => shown(find.byKey(const Key('recentBackup0'))));
    await tester.tap(find.byKey(const Key('backupRestore')));
    await tester.pumpAndSettle();
    expect(find.text('Choose a backup'), findsOneWidget);
    await tester.tap(find.byKey(const Key('backupPick0')));
    await tester.pumpAndSettle();
    expect(find.text('Restore this backup?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('restoreConfirm')));
    await tester.pump();
    await waitFor(tester, () => !shown(find.byKey(const Key('restorePhase'))));
    await tester.pumpAndSettle();
    expect(find.text('Backup restored'), findsOneWidget);
    expect(await partyNames(tester, s.h), ['Imran Butt']);
    await tester.pump(const Duration(seconds: 5));
    await s.h.dispose(tester);
  });

  testWidgets('a failed download leaves the phone as it was', (tester) async {
    final store = FakeCloudStore()..signedIn = 'shop@example.com';
    final s = await open(
      tester,
      store: store,
      prefs: {PrefKeys.backupAccount: 'shop@example.com'},
      before: (h, dir) async {
        await backUpTo(
          store,
          BackupService(h.db, PhotoStore(root: () async => dir)),
          SettingsRepository(h.db),
          photos: true,
        );
        await h.shop.addParty(
          businessId: h.businessId,
          kind: PartyKind.customer,
          name: 'Sana Bakery',
        );
      },
      at: Routes.backupSettings,
    );
    store.failDownload = true;
    await tester.tap(find.byKey(const Key('backupRestore')));
    await waitFor(tester, () => shown(find.byKey(const Key('backupPick0'))));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('backupPick0')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('restoreConfirm')));
    await waitFor(tester, () => shown(find.text("Couldn't restore")));
    expect(
      find.textContaining('Nothing on this phone was changed'),
      findsOneWidget,
    );
    expect(await partyNames(tester, s.h), ['Sana Bakery']);
    await s.h.dispose(tester);
  });

  testWidgets('Welcome → I have a backup → restore', (tester) async {
    // A backup made on the old phone.
    final store = FakeCloudStore();
    final old = (await tester.runAsync(() => Harness.create()))!;
    await tester.runAsync(() async {
      final dir = await Directory.systemTemp.createTemp('old_phone');
      await old.shop.addParty(
        businessId: old.businessId,
        kind: PartyKind.customer,
        name: 'Imran Butt',
      );
      await backUpTo(
        store,
        BackupService(old.db, PhotoStore(root: () async => dir)),
        SettingsRepository(old.db),
        photos: true,
      );
      await store.disconnect();
      await old.db.close();
      await dir.delete(recursive: true);
    });

    store.connects = 0;
    final s = await open(tester, store: store, onboarded: false);
    expect(find.text('Get started'), findsOneWidget);
    await tester.tap(find.byKey(const Key('welcomeRestore')));
    await waitFor(tester, () => shown(find.byKey(const Key('backupPick0'))));
    expect(store.connects, 1);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('backupPick0')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('restoreConfirm')));
    await tester.pump();
    await waitFor(tester, () => !shown(find.byKey(const Key('restorePhase'))));
    expect(await partyNames(tester, s.h), ['Imran Butt']);
    final rows = await s.h.run(
      tester,
      () => s.h.db.select(s.h.db.settings).get(),
    );
    final prefs = {for (final r in rows) r.key: r.value};
    expect(prefs[PrefKeys.onboarded], 'true');
    expect(prefs[PrefKeys.backupAccount], 'shop@example.com');
    await tester.pump(const Duration(seconds: 5));
    await s.h.dispose(tester);
  });

  testWidgets('no backup for 3 days: red on More, a to-do in Reminders', (
    tester,
  ) async {
    final last = DateTime.now().subtract(const Duration(days: 5));
    final s = await open(
      tester,
      prefs: {
        PrefKeys.backupAccount: 'shop@example.com',
        PrefKeys.backupLastAt: '${last.millisecondsSinceEpoch}',
      },
      at: Routes.reminders,
    );
    expect(find.text('No backup for 5 days'), findsOneWidget);
    expect(find.text('Back up now to keep your khata safe'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('reminderbackup')));
    await tester.pumpAndSettle();
    expect(find.text('Backup & restore'), findsOneWidget);
    expect(find.text('No backup for 5 days'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    final sub = tester.widget<Text>(find.text('No backup for 5 days'));
    expect(sub.style?.color, isNot(const Color(0xFF6B7280)));
    await s.h.dispose(tester);
  });
}
