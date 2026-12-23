import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shop_galla/core/domain/party_kind.dart';
import 'package:shop_galla/data/db/app_database.dart';
import 'package:shop_galla/data/repositories/entry_draft.dart';
import 'package:shop_galla/features/cashbook/presentation/cash_entry_screen.dart';
import 'package:shop_galla/features/entries/presentation/success_screen.dart';
import 'package:shop_galla/shared/widgets/calc_keypad.dart';

import '../helpers/harness.dart';

Future<void> keys(WidgetTester tester, String seq) async {
  for (final k in seq.split(' ')) {
    await tester.tap(
      find.descendant(of: find.byType(CalcKeypad), matching: find.text(k)),
    );
    await tester.pump();
  }
}

String amount(WidgetTester tester, String key) => tester
    .widgetList<RichText>(
      find.descendant(
        of: find.byKey(ValueKey(key)),
        matching: find.byType(RichText),
      ),
    )
    .map((t) => t.text.toPlainText())
    .join();

void main() {
  testWidgets('cash sale in, expense out, payments and opening show', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final h = await Harness.pumpNew(tester);
    final cashId = await h.run(tester, () async {
      final cash = await h.shop.cashAccount(h.businessId);
      final now = DateTime.now();
      // Yesterday's cash makes today's opening.
      await h.ledger.addEntry(
        EntryDraft(
          businessId: h.businessId,
          kind: EntryKind.cashIn,
          amount: 100000,
          date: DateTime(now.year, now.month, now.day - 1, 18),
          accountId: cash.id,
        ),
      );
      return cash.id;
    });
    await h.start(tester);
    await tester.tap(find.text('Cash book'));
    await Harness.settle(tester);
    expect(find.text('Opening Rs 1,000'), findsOneWidget);
    expect(amount(tester, 'cashInHand'), 'Rs 1,000');
    expect(find.text('No entries'), findsOneWidget);

    // Cash in: a cash sale of 4,800.
    await tester.tap(find.byKey(const Key('cashInButton')));
    await tester.pumpAndSettle();
    expect(find.byType(CashEntryScreen), findsOneWidget);
    await keys(tester, '4 8 0 0');
    expect(find.text('Cash in hand now: Rs 5,800'), findsOneWidget);
    await Harness.tapAndSettle(tester, find.byKey(const Key('saveCashButton')));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(SuccessScreen), findsOneWidget);
    expect(find.text('Sale saved'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('successAccountBalance'))).data,
      'Rs 5,800',
    );
    await tester.tap(find.byKey(const Key('doneButton')));
    await tester.pumpAndSettle();
    await Harness.settle(tester);
    expect(find.text('Cash sale'), findsOneWidget);
    expect(amount(tester, 'cashInHand'), 'Rs 5,800');
    expect(amount(tester, 'cashInToday'), 'In todayRs 4,800');

    // Cash out for Gas becomes a shop expense.
    await tester.tap(find.byKey(const Key('cashOutButton')));
    await tester.pumpAndSettle();
    await keys(tester, '2 6 0 0');
    await tester.ensureVisible(find.text('Gas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gas'));
    await tester.pump();
    await Harness.tapAndSettle(tester, find.byKey(const Key('saveCashButton')));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Expense saved'), findsOneWidget);
    await tester.pump(SuccessScreen.autoClose);
    await tester.pumpAndSettle();
    await Harness.settle(tester);
    expect(find.byType(SuccessScreen), findsNothing);
    final gas = await h.run(
      tester,
      () => (h.db.select(
        h.db.entries,
      )..where((e) => e.kind.equalsValue(EntryKind.expense))).getSingle(),
    );
    expect(gas.amount, 260000);
    expect(gas.categoryId, isNotNull);
    expect(gas.accountId, cashId);
    expect(amount(tester, 'cashOutToday'), 'Out todayRs 2,600');

    // A payment taken in cash elsewhere shows up by itself (rule 3).
    // One write per run: a stream re-query started on the test clock would
    // hold the next write's transaction.
    final imran = await h.run(
      tester,
      () => h.shop.addParty(
        businessId: h.businessId,
        kind: PartyKind.customer,
        name: 'Imran Butt',
      ),
    );
    await Harness.settle(tester);
    await h.run(tester, () async {
      await h.ledger.addEntry(
        EntryDraft(
          businessId: h.businessId,
          partyId: imran,
          kind: EntryKind.got,
          amount: 200000,
          date: DateTime.now(),
          accountId: cashId,
        ),
      );
    });
    await Harness.settle(tester);
    expect(find.text('Imran Butt paid'), findsOneWidget);
    expect(find.text('3 entries'), findsOneWidget);
    expect(amount(tester, 'cashInHand'), 'Rs 5,200');
    await h.dispose(tester);
  });
}
