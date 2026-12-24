import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:image/image.dart' as im;
import 'package:shop_galla/app/prefs.dart';
import 'package:shop_galla/app/providers.dart';
import 'package:shop_galla/app/router.dart';
import 'package:shop_galla/core/domain/party_kind.dart';
import 'package:shop_galla/core/photos/photo_store.dart';
import 'package:shop_galla/data/db/app_database.dart';
import 'package:shop_galla/features/more/presentation/more_screen.dart';
import 'package:shop_galla/features/onboarding/presentation/steps/welcome_step.dart';
import 'package:shop_galla/features/settings/application/settings_actions.dart';

import '../helpers/harness.dart';

Uint8List qrPng() => Uint8List.fromList(
  im.encodePng(
    im.Image(width: 1600, height: 1600)..clear(im.ColorRgb8(0, 0, 0)),
  ),
);

Future<(Harness, Directory)> open(WidgetTester tester, [String? at]) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final dir = (await tester.runAsync(
    () => Directory.systemTemp.createTemp('settings'),
  ))!;
  addTearDown(() {
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  });
  final h = await Harness.pumpNew(tester);
  h.overrides
    ..add(
      photoStoreProvider.overrideWithValue(PhotoStore(root: () async => dir)),
    )
    ..add(qrPickerProvider.overrideWithValue(() async => qrPng()));
  await h.start(tester);
  if (at != null) {
    final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
    unawaited(router.push(at));
    await tester.pumpAndSettle();
  }
  return (h, dir);
}

/// Real time for isolates and file work, until [done] (or 5 s).
Future<void> waitFor(WidgetTester tester, bool Function() done) async {
  for (var i = 0; i < 50 && !done(); i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();
  }
}

Finder moreList() => find.descendant(
  of: find.byType(MoreScreen),
  matching: find.byType(Scrollable),
);

Future<Business> business(Harness h) => (h.db.select(
  h.db.businesses,
)..where((b) => b.id.equals(h.businessId))).getSingle();

void main() {
  test('the payment QR is stored small, by a relative path', () async {
    final dir = await Directory.systemTemp.createTemp('qr');
    addTearDown(() => dir.deleteSync(recursive: true));
    final photos = PhotoStore(root: () async => dir);
    final first = await storePaymentQr(
      photos,
      qrPng(),
      now: DateTime(2026, 12, 24),
    );
    expect(first, startsWith('brand/payment_qr_'));
    final f = await photos.file(first!);
    expect(im.decodeJpg(f.readAsBytesSync())!.width, 1000);
    final second = await storePaymentQr(
      photos,
      qrPng(),
      old: first,
      now: DateTime(2026, 12, 25),
    );
    expect(second, isNot(first));
    expect(f.existsSync(), isFalse, reason: 'the old picture goes');
  });

  testWidgets('More: sections, business profile, sounds', (tester) async {
    final (h, _) = await open(tester);
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    expect(find.text('MY SHOP'), findsOneWidget);
    expect(find.text('APP'), findsOneWidget);
    expect(find.text('Ali General Store'), findsOneWidget);

    await tester.tap(find.byKey(const Key('moreProfile')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('profilePhone')),
        matching: find.byType(EditableText),
      ),
      '0300 1234567',
    );
    await tester.tap(find.byKey(const Key('profileType_medical')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('profileSave')));
    await Harness.settle(tester);
    await tester.pumpAndSettle();
    final b = await h.run(tester, () => business(h));
    expect((b.phone, b.type), ('+923001234567', 'medical'));
    expect(find.text('Ali General Store · 0300 1234567'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3)); // the "Saved" toast
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.byKey(const Key('moreSoundsSwitch')),
      200,
      scrollable: moreList().first,
    );
    await tester.ensureVisible(find.byKey(const Key('moreSoundsSwitch')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('moreSoundsSwitch')));
    await Harness.settle(tester);
    final rows = await h.run(tester, () => h.db.select(h.db.settings).get());
    expect(rows.firstWhere((r) => r.key == PrefKeys.sounds).value, 'true');
    await h.dispose(tester);
  });

  testWidgets('Payment QR: pick, shows on More, remove', (tester) async {
    final (h, dir) = await open(tester, Routes.paymentQr);
    await tester.tap(find.byKey(const Key('qrPick')));
    await waitFor(
      tester,
      () =>
          find.byType(CircularProgressIndicator).evaluate().isEmpty &&
          find.byKey(const Key('qrRemove')).evaluate().isNotEmpty,
    );
    var b = await h.run(tester, () => business(h));
    expect(b.paymentQrPath, startsWith('brand/'));
    expect(File('${dir.path}/${b.paymentQrPath}').existsSync(), isTrue);

    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('qrNote')),
        matching: find.byType(EditableText),
      ),
      'Easypaisa',
    );
    await Harness.settle(tester);
    b = await h.run(tester, () => business(h));
    expect(b.paymentNote, 'Easypaisa');

    await tester.tap(find.byKey(const Key('qrRemove')));
    await waitFor(
      tester,
      () => find.byKey(const Key('qrRemove')).evaluate().isEmpty,
    );
    b = await h.run(tester, () => business(h));
    expect(b.paymentQrPath, isNull);
    await h.dispose(tester);
  });

  testWidgets('Language & currency also sets the business currency', (
    tester,
  ) async {
    final (h, _) = await open(tester, Routes.languageSettings);
    await tester.tap(find.textContaining('INR'));
    await Harness.settle(tester);
    await tester.pumpAndSettle();
    final b = await h.run(tester, () => business(h));
    expect(b.currency, 'INR');
    await h.dispose(tester);
  });

  testWidgets('Delete all data wipes the phone and starts again', (
    tester,
  ) async {
    final (h, dir) = await open(tester);
    await h.run(
      tester,
      () => h.shop.addParty(
        businessId: h.businessId,
        kind: PartyKind.customer,
        name: 'Imran Butt',
      ),
    );
    await tester.runAsync(
      () => Directory('${dir.path}/photos').create(recursive: true),
    );
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('moreDeleteAll')),
      300,
      scrollable: moreList().first,
    );
    await tester.ensureVisible(find.byKey(const Key('moreDeleteAll')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('moreDeleteAll')));
    await tester.pumpAndSettle();
    final go = tester.widget<TextButton>(find.byKey(const Key('deleteAllGo')));
    expect(go.onPressed, isNull, reason: 'needs DELETE typed');
    await tester.enterText(find.byKey(const Key('deleteAllConfirm')), 'delete');
    await tester.pump();
    await tester.tap(find.byKey(const Key('deleteAllGo')));
    await waitFor(tester, () => find.byType(WelcomeStep).evaluate().isNotEmpty);
    await tester.pumpAndSettle();
    expect(find.byType(WelcomeStep), findsOneWidget);
    final counts = await h.run(
      tester,
      () async => (
        (await h.db.select(h.db.parties).get()).length,
        (await h.db.select(h.db.businesses).get()).length,
        (await h.db.select(h.db.settings).get()).length,
      ),
    );
    expect(counts, (0, 0, 0));
    expect(Directory('${dir.path}/photos').existsSync(), isFalse);
    await h.dispose(tester);
  });
}
