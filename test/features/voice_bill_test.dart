import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shop_galla/app/prefs.dart';
import 'package:shop_galla/app/router.dart';
import 'package:shop_galla/core/domain/party_kind.dart';
import 'package:shop_galla/core/voice/speech_engine.dart';
import 'package:shop_galla/data/db/app_database.dart';
import 'package:shop_galla/data/repositories/product_repository.dart';
import 'package:shop_galla/features/entries/presentation/success_screen.dart';
import 'package:shop_galla/features/voice/presentation/voice_bill_check_screen.dart';
import 'package:shop_galla/features/voice/presentation/voice_bill_screen.dart';
import 'package:shop_galla/shared/widgets/buttons.dart';

import '../helpers/harness.dart';
import 'voice_entry_test.dart' show FakeSpeech;

/// A shop with Daal masoor (also called "daal") and Lux sabun.
Future<Harness> shop(WidgetTester tester, FakeSpeech speech) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final h = await Harness.pumpNew(tester);
  h.overrides.add(speechEngineProvider.overrideWithValue(speech));
  await h.run(tester, () async {
    final products = ProductRepository(h.db);
    final daal = await products.add(
      h.businessId,
      const ProductDraft(name: 'Daal masoor', unit: 'kg', unitPrice: 30000),
    );
    await products.addAlias(daal, 'daal');
    await products.add(
      h.businessId,
      const ProductDraft(name: 'Lux sabun', unitPrice: 12000),
    );
  });
  return h;
}

Future<void> open(WidgetTester tester, Harness h, String location) async {
  await h.start(tester);
  final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
  unawaited(router.push(location));
  await tester.pump();
  await tester.pump();
  await Harness.settle(tester);
  await tester.pump();
}

Future<void> speak(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('voiceBillMic')));
  await tester.pump();
  await tester.pump();
  await Harness.settle(tester);
  await tester.pump();
}

bool enabled(WidgetTester tester, String key) =>
    tester.widget<BigButton>(find.byKey(Key(key))).onPressed != null;

void main() {
  testWidgets('speak, check, use the last price, cash sale', (tester) async {
    final h = await shop(
      tester,
      FakeSpeech('Daal aadha kilo 150, lux sabun ek'),
    );
    await open(tester, h, Routes.voiceBill);
    expect(find.byKey(const Key('voiceBillTip')), findsOneWidget);
    expect(find.text('Hold the mic and speak'), findsOneWidget);

    await speak(tester);
    expect(find.text('BILL SO FAR · 2'), findsOneWidget);
    expect(find.text('Daal masoor'), findsOneWidget);
    expect(find.text('½ kg'), findsOneWidget);

    await tester.tap(find.byKey(const Key('voiceBillCheck')));
    await tester.pumpAndSettle();
    expect(find.byType(VoiceBillCheckScreen), findsOneWidget);
    expect(find.text('1 line needs a price. Tap it to fix.'), findsOneWidget);
    expect(find.text('½ kg · Rs 300 / kg'), findsOneWidget);
    expect(find.text('+ Lux sabun when priced'), findsOneWidget);
    expect(enabled(tester, 'voiceCashSale'), isFalse, reason: 'no guesses');
    expect(enabled(tester, 'voiceUdhaar'), isFalse);

    await tester.tap(find.byKey(const Key('voiceUse1')));
    await tester.pump();
    expect(find.byKey(const Key('voiceBillBanner')), findsNothing);
    expect(enabled(tester, 'voiceCashSale'), isTrue);

    await tester.tap(find.byKey(const Key('voiceCashSale')));
    await Harness.settle(tester);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(SuccessScreen), findsOneWidget);
    final e = (await h.db.select(h.db.entries).get()).last;
    expect(
      (e.kind, e.isSale, e.amount, e.source),
      (EntryKind.cashIn, true, 27000, EntrySource.voice),
    );
    expect(e.voiceText, 'Daal aadha kilo 150, lux sabun ek');
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    await h.dispose(tester);
  });

  testWidgets('from a bill: Add by voice, fix one line, udhaar', (
    tester,
  ) async {
    final h = await shop(tester, FakeSpeech('lux sabun ek'));
    final party = await h.run(
      tester,
      () => h.shop.addParty(
        businessId: h.businessId,
        kind: PartyKind.customer,
        name: 'Imran Butt',
      ),
    );
    await open(tester, h, Routes.bill(partyId: party));
    await tester.tap(find.byKey(const Key('billAddByVoice')));
    await tester.pumpAndSettle();
    expect(find.byType(VoiceBillScreen), findsOneWidget);
    await speak(tester);
    await tester.tap(find.byKey(const Key('voiceBillCheck')));
    await tester.pumpAndSettle();
    expect(find.text('Imran Butt'), findsOneWidget);

    await tester.tap(find.text('Lux sabun'));
    await tester.pumpAndSettle();
    expect(find.text('Heard: “lux sabun ek”'), findsOneWidget);
    expect(find.text('Last price Rs 120'), findsOneWidget);
    await tester.tap(find.byKey(const Key('fixLastPrice')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('fixSave')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('voiceBillBanner')), findsNothing);

    await tester.tap(find.byKey(const Key('voiceUdhaar')));
    await Harness.settle(tester);
    await tester.pump(const Duration(milliseconds: 500));
    final e = (await h.db.select(h.db.entries).get()).last;
    expect((e.partyId, e.kind, e.amount), (party, EntryKind.gave, 12000));
    final p = await (h.db.select(
      h.db.parties,
    )..where((x) => x.id.equals(party))).getSingle();
    expect(p.balance, 12000);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    await h.dispose(tester);
  });

  testWidgets('back with lines asks first; Keep stays', (tester) async {
    final h = await shop(tester, FakeSpeech('cheeni ek kilo 160'));
    await open(tester, h, Routes.voiceBill);
    await speak(tester);
    expect(find.text('Cheeni'), findsOneWidget);
    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    await nav.maybePop();
    await tester.pumpAndSettle();
    expect(find.text('Discard this bill?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('voiceBillKeep')));
    await tester.pumpAndSettle();
    expect(find.byType(VoiceBillScreen), findsOneWidget);
    expect(find.text('Cheeni'), findsOneWidget);
    await h.dispose(tester);
  });

  testWidgets('Settings → Voice: tap mode and price check', (tester) async {
    final h = await shop(tester, FakeSpeech(''));
    await open(tester, h, Routes.voiceSettings);
    await tester.tap(find.byKey(const Key('voiceMicTap')));
    await tester.tap(find.byKey(const Key('voicePriceCheck')));
    await tester.tap(find.byKey(const Key('voiceLang_ur')));
    await Harness.settle(tester);
    await tester.pump();
    final rows = {
      for (final r in await h.db.select(h.db.settings).get()) r.key: r.value,
    };
    expect(
      (
        rows[PrefKeys.voiceMic],
        rows[PrefKeys.voicePriceCheck],
        rows[PrefKeys.voiceLang],
      ),
      ('tap', 'false', 'ur'),
    );
    await h.dispose(tester);
  });
}
