import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shop_galla/app/router.dart';
import 'package:shop_galla/core/domain/party_kind.dart';
import 'package:shop_galla/data/db/app_database.dart';
import 'package:shop_galla/features/entries/application/entry_rules.dart';
import 'package:shop_galla/features/entries/presentation/add_entry_screen.dart';
import 'package:shop_galla/shared/widgets/calc_keypad.dart';

import '../helpers/harness.dart';

Future<void> keys(WidgetTester tester, String seq) async {
  for (final k in seq.characters) {
    await tester.tap(
      find.descendant(of: find.byType(CalcKeypad), matching: find.text(k)),
    );
    await tester.pump();
  }
}

Future<(Harness, int)> openAddEntry(
  WidgetTester tester,
  EntryKind kind, {
  PartyKind partyKind = PartyKind.customer,
  int opening = 0,
  int? limit,
}) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final h = await Harness.pumpNew(tester);
  final id = await h.run(
    tester,
    () => h.shop.addParty(
      businessId: h.businessId,
      kind: partyKind,
      name: 'Hamza Khan',
      phone: '+923126690451',
      openingBalance: opening,
      creditLimit: limit,
    ),
  );
  await h.start(tester);
  final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
  unawaited(router.push(Routes.addEntry(id, kind)));
  await tester.pumpAndSettle();
  expect(find.byType(AddEntryScreen), findsOneWidget);
  return (h, id);
}

Future<void> saveAndSettle(WidgetTester tester, Harness h) async {
  await Harness.tapAndSettle(tester, find.byKey(const Key('saveEntryButton')));
  // Success screen, then it closes by itself after 3 s.
  await tester.pump(const Duration(seconds: 4));
  await tester.pumpAndSettle();
}

void main() {
  group('EntryRules', () {
    Party party({
      int balance = 0,
      int? limit,
      PartyKind k = PartyKind.customer,
    }) => Party(
      id: 1,
      businessId: 1,
      kind: k,
      name: 'X',
      balance: balance,
      creditLimit: limit,
      tag: PartyTag.none,
      createdAt: DateTime(2026),
    );

    test('over limit only for udhaar to customers with a limit', () {
      expect(
        EntryRules.overLimit(
          party(balance: 215000, limit: 500000),
          EntryKind.gave,
          408000,
        ),
        isTrue,
      );
      expect(
        EntryRules.overLimit(
          party(balance: 215000, limit: 500000),
          EntryKind.gave,
          285000,
        ),
        isFalse,
      );
      expect(
        EntryRules.overLimit(
          party(balance: 215000, limit: 500000),
          EntryKind.got,
          900000,
        ),
        isFalse,
      );
      expect(
        EntryRules.overLimit(party(balance: 215000), EntryKind.gave, 900000),
        isFalse,
      );
      expect(
        EntryRules.overLimit(
          party(limit: 100, k: PartyKind.supplier),
          EntryKind.bought,
          900,
        ),
        isFalse,
      );
      expect(
        EntryRules.roomUnderLimit(party(balance: 215000, limit: 500000)),
        285000,
      );
      expect(
        EntryRules.roomUnderLimit(party(balance: 600000, limit: 500000)),
        0,
      );
    });
  });

  testWidgets('gave with keypad math, note and due date', (tester) async {
    final (h, id) = await openAddEntry(tester, EntryKind.gave, opening: 225000);
    expect(find.text('You gave to Hamza Khan'), findsOneWidget);
    await keys(tester, '1200+300');
    expect(find.text('= Rs 1,500'), findsOneWidget);
    expect(find.text('New balance: Rs 3,750 due'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('entryNote')), 'Atta 10kg');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    await saveAndSettle(tester, h);
    expect(find.byType(AddEntryScreen), findsNothing);
    final (p, e) = await h.run(tester, () async {
      final p = await (h.db.select(
        h.db.parties,
      )..where((t) => t.id.equals(id))).getSingle();
      final e = await (h.db.select(
        h.db.entries,
      )..where((t) => t.kind.equalsValue(EntryKind.gave))).getSingle();
      return (p, e);
    });
    expect(p.balance, 375000);
    expect(e.amount, 150000);
    expect(e.note, 'Atta 10kg');
    expect(e.accountId, isNull);
    await h.dispose(tester);
  });

  testWidgets('got goes into the cash account', (tester) async {
    final (h, id) = await openAddEntry(tester, EntryKind.got, opening: 225000);
    expect(find.text('Via Cash in galla'), findsOneWidget);
    expect(find.byKey(const Key('dueDatePill')), findsNothing);
    await keys(tester, '2000');
    expect(find.text('New balance: Rs 250 due'), findsOneWidget);
    await saveAndSettle(tester, h);
    final (p, cash) = await h.run(tester, () async {
      final p = await (h.db.select(
        h.db.parties,
      )..where((t) => t.id.equals(id))).getSingle();
      return (p, await h.shop.cashAccount(h.businessId));
    });
    expect(p.balance, 25000);
    expect(cash.balance, 200000);
    await h.dispose(tester);
  });

  testWidgets('over limit: give only up to the limit', (tester) async {
    final (h, id) = await openAddEntry(
      tester,
      EntryKind.gave,
      opening: 215000,
      limit: 500000,
    );
    await keys(tester, '4080');
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('saveEntryButton')));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
    expect(find.text('Over udhaar limit'), findsOneWidget);
    expect(find.text('Rs 6,230'), findsOneWidget);
    expect(find.text('Give only Rs 2,850 (up to limit)'), findsOneWidget);
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('giveUpToLimit')));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();
    final p = await h.run(
      tester,
      () => (h.db.select(
        h.db.parties,
      )..where((t) => t.id.equals(id))).getSingle(),
    );
    expect(p.balance, 500000);
    await h.dispose(tester);
  });

  testWidgets('back with an amount asks before discarding', (tester) async {
    final (h, _) = await openAddEntry(tester, EntryKind.gave);
    await keys(tester, '5');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Discard this entry?'), findsOneWidget);
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(find.byType(AddEntryScreen), findsNothing);
    await h.dispose(tester);
  });
}
