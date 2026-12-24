import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:shop_galla/data/db/app_database.dart';
import 'package:shop_galla/data/repositories/entry_draft.dart';
import 'package:shop_galla/features/cashbook/presentation/cash_entry_screen.dart';
import 'package:shop_galla/features/entries/presentation/success_screen.dart';

import '../helpers/harness.dart';

String rich(WidgetTester tester, String key) => tester
    .widgetList<RichText>(
      find.descendant(
        of: find.byKey(ValueKey(key)),
        matching: find.byType(RichText),
      ),
    )
    .map((t) => t.text.toPlainText())
    .join();

void main() {
  testWidgets('month totals, add category, add bill, pay it', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final h = await Harness.pumpNew(tester);
    final now = DateTime.now();
    await h.run(tester, () async {
      final cash = await h.shop.cashAccount(h.businessId);
      final cats = await h.db.select(h.db.expenseCategories).get();
      int cat(String n) => cats.firstWhere((c) => c.name == n).id;
      Future<void> spend(String c, int amount, DateTime date) =>
          h.ledger.addEntry(
            EntryDraft(
              businessId: h.businessId,
              kind: EntryKind.expense,
              amount: amount,
              date: date,
              accountId: cash.id,
              categoryId: cat(c),
            ),
          );
      await spend('Rent', 2500000, DateTime(now.year, now.month, 1, 10));
      await spend('Gas', 260000, DateTime(now.year, now.month, now.day, 10));
      await spend('Rent', 5420000, DateTime(now.year, now.month - 1, 3, 10));
    });
    await h.start(tester);
    await tester.tap(find.text('Cash book'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Shop expenses'));
    await Harness.settle(tester);

    expect(find.text('Spent this month'), findsOneWidget);
    expect(rich(tester, 'monthSpent'), 'Rs 27,600');
    final prev = DateFormat.MMM('en').format(DateTime(now.year, now.month - 1));
    expect(find.text('$prev: Rs 54,200'), findsOneWidget);
    expect(find.text('Rs 25,000'), findsOneWidget);
    expect(find.text('Bank charges'), findsNothing);

    // A new category.
    await tester.tap(find.byKey(const Key('addCategoryTile')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('newCategoryName')), 'Repairs');
    await Harness.tapAndSettle(tester, find.byKey(const Key('saveCategory')));
    await tester.pumpAndSettle();
    expect(find.text('Repairs'), findsOneWidget);

    // A one-off electricity bill.
    await tester.tap(find.byKey(const Key('addBillButton')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('billName')),
      'Electricity bill',
    );
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('billAmount')),
        matching: find.byType(TextField),
      ),
      '8450',
    );
    await tester.tap(find.byType(Switch).last);
    await tester.pump();
    await Harness.tapAndSettle(tester, find.byKey(const Key('saveBillButton')));
    await tester.pumpAndSettle();
    expect(find.text('Electricity bill'), findsOneWidget);
    final bill = await h.run(
      tester,
      () => h.db.select(h.db.reminders).getSingle(),
    );

    // Paid → the expense form, filled in, Electricity picked.
    await tester.ensureVisible(find.byKey(ValueKey('billPaid${bill.id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey('billPaid${bill.id}')));
    await tester.pumpAndSettle();
    expect(find.byType(CashEntryScreen), findsOneWidget);
    expect(find.text('Add expense'), findsOneWidget);
    expect(find.text('8,450'), findsOneWidget);
    await Harness.tapAndSettle(tester, find.byKey(const Key('saveCashButton')));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Expense saved'), findsOneWidget);
    await tester.pump(SuccessScreen.autoClose);
    await tester.pumpAndSettle();
    await Harness.settle(tester);

    final paid = await h.run(
      tester,
      () => (h.db.select(
        h.db.entries,
      )..where((e) => e.note.equals('Electricity bill'))).getSingle(),
    );
    expect(paid.amount, 845000);
    expect(paid.kind, EntryKind.expense);
    final electricity = await h.run(
      tester,
      () => (h.db.select(
        h.db.expenseCategories,
      )..where((c) => c.name.equals('Electricity'))).getSingle(),
    );
    expect(paid.categoryId, electricity.id);
    expect(find.text('Electricity bill'), findsNothing);
    expect(rich(tester, 'monthSpent'), 'Rs 36,050');
    await h.dispose(tester);
  });
}
