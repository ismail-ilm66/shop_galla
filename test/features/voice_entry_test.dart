import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shop_galla/app/prefs.dart';
import 'package:shop_galla/app/router.dart';
import 'package:shop_galla/core/domain/party_kind.dart';
import 'package:shop_galla/core/voice/speech_engine.dart';
import 'package:shop_galla/data/db/app_database.dart';
import 'package:shop_galla/features/entries/presentation/add_entry_screen.dart';
import 'package:shop_galla/features/entries/presentation/success_screen.dart';

import '../helpers/harness.dart';

/// Says [next] when listening starts.
class FakeSpeech implements SpeechEngine {
  FakeSpeech(this.next, {this.offline = true});

  String next;
  final bool offline;
  int starts = 0;

  @override
  Future<SpeechReady> prepare(String lang) async =>
      SpeechReady(ok: true, localeId: 'ur-PK', offline: offline);

  @override
  Future<void> start({
    required String localeId,
    required void Function(String text, bool done) onText,
    void Function(double level)? onLevel,
  }) async {
    starts++;
    final words = next.split(' ');
    scheduleMicrotask(() {
      onLevel?.call(0.6);
      onText(words.take(2).join(' '), false);
      onText(next, true);
    });
  }

  @override
  Future<void> stop() async {}

  @override
  Future<void> cancel() async {}
}

Future<Harness> open(
  WidgetTester tester,
  FakeSpeech speech,
  List<(String, PartyKind)> parties,
) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final h = await Harness.pumpNew(tester);
  h.overrides.add(speechEngineProvider.overrideWithValue(speech));
  for (final (name, kind) in parties) {
    await h.run(
      tester,
      () => h.shop.addParty(businessId: h.businessId, kind: kind, name: name),
    );
  }
  await h.start(tester);
  final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
  unawaited(router.push(Routes.voiceEntry));
  await tester.pump();
  await tester.pump();
  await Harness.settle(tester);
  await tester.pump();
  return h;
}

Future<Entry> lastEntry(Harness h) async =>
    (await h.db.select(h.db.entries).get()).last;

void main() {
  testWidgets('understood, then saved by itself after 2 s', (tester) async {
    final h = await open(tester, FakeSpeech('Imran ko 1200 ka saman diya'), [
      ('Imran Butt', PartyKind.customer),
      ('Sana Malik', PartyKind.customer),
    ]);
    expect(find.text('“Imran ko 1200 ka saman diya”'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('voiceUnderstood')),
        matching: find.text('Imran Butt'),
      ),
      findsOneWidget,
    );
    expect(find.text('YOU GAVE'), findsOneWidget);
    expect(find.text('Note: saman · Today'), findsOneWidget);
    expect(find.text('Saving in 2 s · tap Edit to change'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2100));
    await Harness.settle(tester);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(SuccessScreen), findsOneWidget);
    final e = await lastEntry(h);
    expect(
      (e.kind, e.amount, e.note, e.source, e.voiceText),
      (
        EntryKind.gave,
        120000,
        'saman',
        EntrySource.voice,
        'Imran ko 1200 ka saman diya',
      ),
    );
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    await h.dispose(tester);
  });

  testWidgets('Edit opens Add entry filled in', (tester) async {
    final h = await open(tester, FakeSpeech('Sana ne 5000 diye'), [
      ('Sana Malik', PartyKind.customer),
    ]);
    expect(find.text('YOU GOT'), findsOneWidget);
    // Tapped before the 2 s are up: nothing saved, the form opens.
    await tester.tap(find.byKey(const Key('voiceEdit')));
    await tester.pumpAndSettle();
    expect(await h.db.select(h.db.entries).get(), isEmpty);
    expect(find.byType(AddEntryScreen), findsOneWidget);
    expect(find.text('5,000'), findsWidgets);
    await h.dispose(tester);
  });

  testWidgets('not sure who: pick from the closest names', (tester) async {
    final h = await open(tester, FakeSpeech('Ali se 500 mile'), [
      ('Ali Raza', PartyKind.customer),
      ('Ali Hassan', PartyKind.customer),
    ]);
    expect(find.text('Who is it?'), findsOneWidget);
    expect(find.byKey(const Key('voiceCountdown')), findsNothing);
    await tester.pump(const Duration(seconds: 3));
    expect(await h.db.select(h.db.entries).get(), isEmpty, reason: 'waits');

    final hassan = (await h.db.select(h.db.parties).get()).firstWhere(
      (p) => p.name == 'Ali Hassan',
    );
    await tester.tap(find.byKey(ValueKey('voiceWho${hassan.id}')));
    await tester.pump();
    expect(find.text('YOU GOT'), findsOneWidget);
    await tester.tap(find.byKey(const Key('voiceSaveNow')));
    await Harness.settle(tester);
    await tester.pump(const Duration(milliseconds: 500));
    final e = await lastEntry(h);
    expect((e.partyId, e.kind, e.amount), (hassan.id, EntryKind.got, 50000));
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    await h.dispose(tester);
  });

  testWidgets('supplier payment; the online notice shows once', (tester) async {
    final h = await open(
      tester,
      FakeSpeech('Paid Usman Traders 3500', offline: false),
      [('Usman Traders', PartyKind.supplier)],
    );
    expect(find.byKey(const Key('voiceOnlineNotice')), findsOneWidget);
    await tester.tap(find.text('Got it'));
    await tester.pump();
    await Harness.settle(tester);
    await tester.pump();
    expect(find.text('PAID'), findsOneWidget);
    final settings = await h.db.select(h.db.settings).get();
    expect(
      settings.any((r) => r.key == PrefKeys.voiceOnlineNotice),
      isTrue,
      reason: 'shown once',
    );
    await tester.tap(find.byKey(const Key('voiceSaveNow')));
    await Harness.settle(tester);
    await tester.pump(const Duration(milliseconds: 500));
    final e = await lastEntry(h);
    expect((e.kind, e.amount), (EntryKind.paid, 350000));
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    await h.dispose(tester);
  });
}
