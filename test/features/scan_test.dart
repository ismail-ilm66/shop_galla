import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:image/image.dart' as img;
import 'package:shop_galla/app/providers.dart';
import 'package:shop_galla/app/router.dart';
import 'package:shop_galla/core/domain/party_kind.dart';
import 'package:shop_galla/core/photos/photo_store.dart';
import 'package:shop_galla/data/db/app_database.dart';
import 'package:shop_galla/features/scan/presentation/scan_bill_screen.dart';

import '../helpers/harness.dart';
import 'add_entry_test.dart' show keys;

Future<(Harness, PhotoStore, int)> open(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final dir = (await tester.runAsync(
    () => Directory.systemTemp.createTemp('scan'),
  ))!;
  addTearDown(() => dir.deleteSync(recursive: true));
  final store = PhotoStore(root: () async => dir);
  final h = await Harness.pumpNew(tester);
  h.overrides.add(photoStoreProvider.overrideWithValue(store));
  final id = await h.run(
    tester,
    () => h.shop.addParty(
      businessId: h.businessId,
      kind: PartyKind.supplier,
      name: 'Usman Traders',
    ),
  );
  await h.start(tester);
  final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
  unawaited(router.push(Routes.addEntry(id, EntryKind.bought)));
  await tester.pumpAndSettle();
  return (h, store, id);
}

/// Opens Scan bill from the form and comes back with a photo, as the
/// shutter would.
Future<StoredPhoto> scan(WidgetTester tester, PhotoStore store) async {
  await Harness.tapAndSettle(tester, find.byKey(const Key('scanBillPill')));
  await tester.pumpAndSettle();
  expect(find.byType(ScanBillScreen), findsOneWidget);
  final photo = (await tester.runAsync(
    () => store.save(img.encodeJpg(img.Image(width: 900, height: 1200))),
  ))!;
  Navigator.of(
    tester.element(find.byType(ScanBillScreen)),
  ).pop(ScanResult(photo: photo, supplier: true));
  await tester.pumpAndSettle();
  await Harness.settle(tester);
  return photo;
}

void main() {
  testWidgets(
    'scan bill attaches its photo to the entry',
    (tester) async {
      final (h, store, id) = await open(tester);
      await Harness.tapAndSettle(tester, find.byKey(const Key('scanBillPill')));
      await tester.pumpAndSettle();
      // No camera in tests: the screen says so and offers the other ways.
      expect(find.byKey(const Key('cameraTrouble')), findsOneWidget);
      expect(
        find.byKey(const Key('scanSupplier')),
        findsNothing,
        reason: 'the party is known',
      );
      await Harness.tapAndSettle(tester, find.byKey(const Key('scanType')));
      await tester.pumpAndSettle();
      expect(find.text('Scan bill'), findsOneWidget);

      final photo = await scan(tester, store);
      expect(find.text('Bill photo'), findsOneWidget);
      await keys(tester, '7450');
      await Harness.tapAndSettle(
        tester,
        find.byKey(const Key('saveEntryButton')),
      );
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      final e = (await h.db.select(h.db.entries).get()).single;
      expect(
        (e.partyId, e.amount, e.photoPath, e.thumbPath),
        (id, 745000, photo.photo, photo.thumb),
      );
      expect(
        (await store.file(photo.photo)).existsSync(),
        isTrue,
        reason: 'a saved entry keeps its photo',
      );
      await h.dispose(tester);
    },
    timeout: const Timeout(Duration(seconds: 60)),
  );

  testWidgets(
    'a retaken or discarded photo is deleted',
    (tester) async {
      final (h, store, _) = await open(tester);
      final first = await scan(tester, store);
      await Harness.tapAndSettle(tester, find.byKey(const Key('scanBillPill')));
      await tester.pumpAndSettle();
      await Harness.tapAndSettle(tester, find.byKey(const Key('photoRetake')));
      await tester.pumpAndSettle();
      final second = (await tester.runAsync(
        () => store.save(img.encodeJpg(img.Image(width: 900, height: 1200))),
      ))!;
      Navigator.of(
        tester.element(find.byType(ScanBillScreen)),
      ).pop(ScanResult(photo: second, supplier: true));
      await tester.pumpAndSettle();
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      expect((await store.file(first.photo)).existsSync(), isFalse);
      expect((await store.file(second.photo)).existsSync(), isTrue);

      // Leaving without saving: the form asks, then the photo goes.
      final nav = Navigator.of(tester.element(find.text('Bill photo')));
      unawaited(nav.maybePop());
      await tester.pumpAndSettle();
      await Harness.tapAndSettle(tester, find.text('Discard'));
      await tester.pumpAndSettle();
      expect(find.text('Bill photo'), findsNothing);
      for (var i = 0; i < 3; i++) {
        await Harness.settle(tester);
      }
      expect((await store.file(second.photo)).existsSync(), isFalse);
      expect((await store.file(second.thumb)).existsSync(), isFalse);
      expect(await h.db.select(h.db.entries).get(), isEmpty);
      await h.dispose(tester);
    },
    timeout: const Timeout(Duration(seconds: 60)),
  );
}
