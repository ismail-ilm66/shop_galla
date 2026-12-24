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
import 'package:shop_galla/features/entries/presentation/success_screen.dart';
import 'package:shop_galla/features/scan/data/bill_parser.dart';
import 'package:shop_galla/features/scan/data/bill_reader.dart';
import 'package:shop_galla/features/scan/presentation/bill_review_screen.dart';
import 'package:shop_galla/features/scan/presentation/hand_bill_screen.dart';
import 'package:shop_galla/features/scan/presentation/scan_bill_screen.dart';

import '../data/bill_parser_test.dart' show ayan;
import '../helpers/harness.dart';
import 'bill_test.dart' show go, save;

/// Opens Bills to complete → Scan, and "takes" a photo.
Future<(Harness, PhotoStore)> scanWith(
  WidgetTester tester,
  TextReader reader,
) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final dir = (await tester.runAsync(
    () => Directory.systemTemp.createTemp('review'),
  ))!;
  addTearDown(() => dir.deleteSync(recursive: true));
  final store = PhotoStore(root: () async => dir);
  final h = await Harness.pumpNew(tester);
  h.overrides.addAll([
    photoStoreProvider.overrideWithValue(store),
    textReaderProvider.overrideWithValue(reader),
  ]);
  await h.start(tester);
  final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
  unawaited(router.push(Routes.billsToComplete));
  await Harness.settle(tester);
  await tester.pumpAndSettle();
  await go(tester, find.byKey(const Key('billsScan')));
  final photo = (await tester.runAsync(
    () => store.save(img.encodeJpg(img.Image(width: 600, height: 900))),
  ))!;
  Navigator.of(
    tester.element(find.byType(ScanBillScreen)),
  ).pop(ScanResult(photo: photo, supplier: true));
  await tester.pumpAndSettle();
  for (var i = 0; i < 4; i++) {
    await Harness.settle(tester);
  }
  await tester.pumpAndSettle();
  return (h, store);
}

void main() {
  testWidgets(
    'Ayan #26139 read, checked and saved',
    (tester) async {
      final (h, _) = await scanWith(tester, (_) async => ayan());
      expect(find.byType(BillReviewScreen), findsOneWidget);
      expect(find.text('Ayan Marketing'), findsOneWidget);
      expect(find.byKey(const Key('reviewNewParty')), findsOneWidget);
      expect(find.text('Invoice # 26139'), findsOneWidget);
      expect(find.text('4.5 Ltr Bottle Canola'), findsOneWidget);
      expect(find.text('4 × 2,982.75'), findsOneWidget);
      expect(find.text('Bill total · items match'), findsOneWidget);
      expect(find.text('Paid now · handwritten, please check'), findsOneWidget);
      expect(find.text('Add to Ayan\'s khata'), findsOneWidget);
      expect(find.text('Save Rs 33,282'), findsOneWidget);

      await save(tester, find.byKey(const Key('reviewSave')));
      expect(find.byType(SuccessScreen), findsOneWidget);
      final parties = await h.db.select(h.db.parties).get();
      expect(parties.single.name, 'Ayan Marketing');
      expect(parties.single.kind, PartyKind.supplier);
      expect(parties.single.balance, 3328200);
      final bought = (await h.db.select(h.db.entries).get()).firstWhere(
        (e) => e.kind == EntryKind.bought,
      );
      expect(bought.photoPath, isNotNull);
      expect(bought.detailsStatus, DetailsStatus.complete);
      expect(await h.db.select(h.db.products).get(), hasLength(3));
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      await h.dispose(tester);
    },
    timeout: const Timeout(Duration(seconds: 120)),
  );

  testWidgets(
    'unreadable → Handwritten bill with the photo',
    (tester) async {
      final (h, _) = await scanWith(
        tester,
        (_) async => const [OcrLine('scribble', 0, 0, 80, 20)],
      );
      expect(find.byType(HandBillScreen), findsOneWidget);
      expect(find.byKey(const Key('couldNotRead')), findsOneWidget);
      expect(find.byKey(const Key('handPhoto')), findsOneWidget);
      await h.dispose(tester);
    },
    timeout: const Timeout(Duration(seconds: 120)),
  );

  testWidgets(
    'slower than 3.5 s → Handwritten bill',
    (tester) async {
      final never = Completer<List<OcrLine>>();
      final (h, _) = await scanWith(tester, (_) => never.future);
      // Settling runs the clock past the 3.5 s limit.
      expect(find.byType(HandBillScreen), findsOneWidget);
      expect(find.byKey(const Key('couldNotRead')), findsOneWidget);
      expect(find.byKey(const Key('handPhoto')), findsOneWidget);
      await h.dispose(tester);
    },
    timeout: const Timeout(Duration(seconds: 120)),
  );
}
