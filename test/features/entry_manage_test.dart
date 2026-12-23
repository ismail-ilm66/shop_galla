import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shop_galla/app/router.dart';
import 'package:shop_galla/core/domain/party_kind.dart';
import 'package:shop_galla/data/db/app_database.dart';
import 'package:shop_galla/data/repositories/entry_draft.dart';
import 'package:shop_galla/features/entries/presentation/edit_entry_screen.dart';
import 'package:shop_galla/features/entries/presentation/edit_history_screen.dart';
import 'package:shop_galla/features/entries/presentation/entry_details_sheet.dart';
import 'package:shop_galla/features/entries/presentation/trash_screen.dart';
import 'package:shop_galla/shared/widgets/calc_keypad.dart';

import '../helpers/harness.dart';

typedef Setup = ({Harness h, int imran, int sana, int entry});

Future<Setup> openLedger(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final h = await Harness.pumpNew(tester);
  final (imran, sana, entry) = await h.run(tester, () async {
    final imran = await h.shop.addParty(
      businessId: h.businessId,
      kind: PartyKind.customer,
      name: 'Imran Butt',
      openingBalance: 225000,
      openingDate: DateTime(2026, 12, 1),
    );
    final sana = await h.shop.addParty(
      businessId: h.businessId,
      kind: PartyKind.customer,
      name: 'Sana Bakery',
    );
    final entry = await h.ledger.addEntry(
      EntryDraft(
        businessId: h.businessId,
        partyId: imran,
        kind: EntryKind.gave,
        amount: 120000,
        note: 'Atta 10kg',
        date: DateTime(2026, 12, 20, 18, 42),
      ),
    );
    return (imran, sana, entry);
  });
  await h.start(tester);
  final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
  unawaited(router.push(Routes.party(imran)));
  await tester.pumpAndSettle();
  return (h: h, imran: imran, sana: sana, entry: entry);
}

Future<Party> party(WidgetTester tester, Harness h, int id) => h.run(
  tester,
  () => (h.db.select(h.db.parties)..where((p) => p.id.equals(id))).getSingle(),
);

Future<Entry> entry(WidgetTester tester, Harness h, int id) => h.run(
  tester,
  () => (h.db.select(h.db.entries)..where((e) => e.id.equals(id))).getSingle(),
);

void main() {
  testWidgets('details → edit amount → history → restore old amount', (
    tester,
  ) async {
    final s = await openLedger(tester);
    await tester.tap(find.text('Atta 10kg'));
    await tester.pumpAndSettle();
    expect(find.byType(EntryDetailsSheet), findsOneWidget);
    expect(find.text('YOU GAVE · UDHAAR'), findsOneWidget);

    await tester.tap(find.byKey(const Key('editEntryAction')));
    await tester.pumpAndSettle();
    expect(find.byType(EditEntryScreen), findsOneWidget);
    // 1200 → 1400: remove "200", type "400".
    for (final k in ['⌫', '⌫', '⌫', '4', '0', '0']) {
      await tester.tap(
        find.descendant(
          of: find.byType(CalcKeypad),
          matching: k == '⌫'
              ? find.byIcon(Icons.backspace_outlined)
              : find.text(k),
        ),
      );
      await tester.pump();
    }
    expect(
      tester.widget<Text>(find.byKey(const Key('editBalancePreview'))).data,
      'Rs 3,450 → Rs 3,650',
    );
    await Harness.tapAndSettle(tester, find.byKey(const Key('saveEditButton')));
    await tester.pumpAndSettle();
    expect(find.byType(EditEntryScreen), findsNothing);
    expect((await party(tester, s.h, s.imran)).balance, 365000);

    final router = GoRouter.of(tester.element(find.byType(Scaffold).last));
    unawaited(router.push(Routes.entryHistory(s.entry)));
    await tester.pumpAndSettle();
    expect(find.byType(EditHistoryScreen), findsOneWidget);
    expect(find.text('Amount changed'), findsOneWidget);
    expect(find.text('Rs 1,200 → Rs 1,400'), findsOneWidget);
    expect(find.text('You gave Rs 1,200 · Atta 10kg'), findsOneWidget);
    // Let the "Changes saved" snackbar go before tapping the bottom button.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    await Harness.tapAndSettle(
      tester,
      find.byKey(const Key('restoreOldAmount')),
    );
    await tester.pumpAndSettle();
    expect((await entry(tester, s.h, s.entry)).amount, 120000);
    expect((await party(tester, s.h, s.imran)).balance, 345000);
    expect(find.text('Rs 1,400 → Rs 1,200'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await s.h.dispose(tester);
  });

  testWidgets('delete → undo, delete → trash → restore', (tester) async {
    final s = await openLedger(tester);
    await tester.tap(find.text('Atta 10kg'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('deleteEntryAction')));
    await tester.pumpAndSettle();
    expect(find.text('Delete this entry?'), findsOneWidget);
    expect(find.text('After delete'), findsOneWidget);
    await Harness.tapAndSettle(
      tester,
      find.byKey(const Key('confirmDeleteEntry')),
    );
    await tester.pumpAndSettle();
    expect((await party(tester, s.h, s.imran)).balance, 225000);
    expect(
      find.text("Entry deleted · Imran's balance is now Rs 2,250"),
      findsOneWidget,
    );
    await tester.tap(find.text('Undo'));
    await Harness.settle(tester);
    expect((await party(tester, s.h, s.imran)).balance, 345000);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // Delete again, then restore from Trash.
    await s.h.run(tester, () => s.h.ledger.deleteEntry(s.entry));
    final router = GoRouter.of(tester.element(find.byType(Scaffold).last));
    unawaited(router.push(Routes.trash));
    await tester.pumpAndSettle();
    expect(find.byType(TrashScreen), findsOneWidget);
    expect(find.text('Imran Butt'), findsOneWidget);
    expect(find.textContaining('30 days left'), findsOneWidget);
    await Harness.tapAndSettle(
      tester,
      find.byKey(ValueKey('restore${s.entry}')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Trash is empty'), findsOneWidget);
    expect((await party(tester, s.h, s.imran)).balance, 345000);
    await tester.pump(const Duration(seconds: 3));
    await s.h.dispose(tester);
  });

  testWidgets('move an entry to another customer', (tester) async {
    final s = await openLedger(tester);
    await tester.tap(find.text('Atta 10kg'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('moveEntryAction')));
    await tester.pumpAndSettle();
    await Harness.tapAndSettle(
      tester,
      find.descendant(
        of: find.byType(ListTile),
        matching: find.text('Sana Bakery'),
      ),
    );
    await tester.pumpAndSettle();
    expect((await party(tester, s.h, s.imran)).balance, 225000);
    expect((await party(tester, s.h, s.sana)).balance, 120000);
    expect(find.text('Moved to Sana Bakery'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await s.h.dispose(tester);
  });
}
