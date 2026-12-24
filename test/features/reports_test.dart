import 'package:archive/archive.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shop_galla/core/domain/party_kind.dart';
import 'package:shop_galla/core/share/share_service.dart';
import 'package:shop_galla/data/db/app_database.dart';
import 'package:shop_galla/data/repositories/entry_draft.dart';
import 'package:shop_galla/features/reports/presentation/profit_screen.dart';
import 'package:shop_galla/features/reports/presentation/reports_screen.dart';

import '../helpers/fake_share.dart';
import '../helpers/harness.dart';

void main() {
  testWidgets(
    'reports: gave vs got, dues by age, highest dues, exports',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final h = await Harness.pumpNew(tester);
      final share = FakeShare();
      h.overrides.add(shareServiceProvider.overrideWithValue(share));
      final now = DateTime.now();
      await h.run(tester, () async {
        Future<int> party(String name, int opening, int daysAgo) =>
            h.shop.addParty(
              businessId: h.businessId,
              kind: PartyKind.customer,
              name: name,
              openingBalance: opening,
              openingDate: now.subtract(Duration(days: daysAgo)),
            );
        await party('Faisal Kiryana', 1860000, 70);
        await party('Sana Bakery', 1280000, 40);
        final imran = await party('Imran Butt', 0, 10);
        await h.ledger.addEntry(
          EntryDraft(
            businessId: h.businessId,
            partyId: imran,
            kind: EntryKind.gave,
            amount: 345000,
            date: now,
          ),
        );
        await h.ledger.addEntry(
          EntryDraft(
            businessId: h.businessId,
            partyId: imran,
            kind: EntryKind.got,
            amount: 100000,
            date: now,
          ),
        );
      });
      await h.start(tester);
      await tester.tap(find.text('Reports').last);
      await Harness.settle(tester);
      await tester.pumpAndSettle();

      expect(find.byType(ReportsScreen), findsOneWidget);
      expect(find.text('Gave Rs 3,450'), findsOneWidget);
      expect(find.text('Got Rs 1,000'), findsOneWidget);
      // Dues by age: 2,450 recent, 12,800 at 40 days, 18,600 at 70 days.
      String amountIn(Key k) => tester
          .widgetList<RichText>(
            find.descendant(of: find.byKey(k), matching: find.byType(RichText)),
          )
          .map((t) => t.text.toPlainText())
          .join(' ');
      expect(amountIn(const Key('age0')), contains('2,450'));
      expect(amountIn(const Key('age1')), contains('12,800'));
      expect(amountIn(const Key('age2')), contains('18,600'));
      // Highest dues, biggest first.
      await tester.drag(find.byType(ListView).first, const Offset(0, -1500));
      await tester.pumpAndSettle();
      final names = tester
          .widgetList<ListTile>(find.byType(ListTile))
          .where((t) => '${t.key}'.contains('highestDue'))
          .map((t) => (t.title! as Text).data)
          .toList();
      expect(names, ['Faisal Kiryana', 'Sana Bakery', 'Imran Butt']);
      await tester.drag(find.byType(ListView).first, const Offset(0, 1500));
      await tester.pumpAndSettle();

      // Excel: a real .xlsx with both sheets.
      await tester.tap(find.byKey(const Key('reportExport')));
      await tester.pumpAndSettle();
      await Harness.tapAndSettle(tester, find.byKey(const Key('exportExcel')));
      await Harness.settle(tester, rounds: 8);
      final xlsx = share.files.entries.singleWhere(
        (e) => e.key.endsWith('.xlsx'),
      );
      final zip = ZipDecoder().decodeBytes(xlsx.value);
      expect(zip.findFile('xl/worksheets/sheet2.xml'), isNotNull);
      expect(
        String.fromCharCodes(zip.findFile('xl/workbook.xml')!.readBytes()!),
        contains('name="Balances"'),
      );

      // PDF.
      await tester.tap(find.byKey(const Key('reportExport')));
      await tester.pumpAndSettle();
      await Harness.tapAndSettle(tester, find.byKey(const Key('exportPdf')));
      await Harness.settle(tester, rounds: 10);
      final pdf = share.files.entries.singleWhere(
        (e) => e.key.endsWith('.pdf'),
      );
      expect(String.fromCharCodes(pdf.value.sublist(0, 5)), '%PDF-');
      await h.dispose(tester);
    },
    timeout: const Timeout(Duration(seconds: 120)),
  );

  testWidgets(
    'profit: opens from Reports, lines, items, no-cost note, months',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final h = await Harness.pumpNew(tester);
      final now = DateTime.now();
      await h.run(tester, () async {
        final cash = (await h.shop.cashAccount(h.businessId)).id;
        await h.ledger.addEntry(
          EntryDraft(
            businessId: h.businessId,
            kind: EntryKind.cashIn,
            amount: 500000,
            date: now,
            accountId: cash,
            isSale: true,
            items: const [
              ItemDraft(
                name: 'Basmati rice 5kg',
                qty: 4000,
                total: 400000,
                unitCost: 90000,
              ),
              ItemDraft(name: 'Loose items', total: 100000),
            ],
          ),
        );
      });
      await h.start(tester);
      await tester.tap(find.text('Reports').last);
      await Harness.settle(tester);
      await tester.pumpAndSettle();
      // Sales 5,000 − cost 3,600 = 1,400.
      expect(
        find.descendant(
          of: find.byKey(const Key('openProfit')),
          matching: find.byWidgetPredicate(
            (w) => w is RichText && w.text.toPlainText().contains('1,400'),
          ),
        ),
        findsOneWidget,
      );
      await Harness.tapAndSettle(tester, find.byKey(const Key('openProfit')));
      await Harness.settle(tester);
      await tester.pumpAndSettle();
      expect(find.byType(ProfitScreen), findsOneWidget);
      String amountIn(Key k) => tester
          .widgetList<RichText>(
            find.descendant(of: find.byKey(k), matching: find.byType(RichText)),
          )
          .map((t) => t.text.toPlainText())
          .join(' ');
      expect(amountIn(const Key('pSales')), contains('5,000'));
      expect(amountIn(const Key('pCogs')), contains('−3,600'));
      expect(amountIn(const Key('pNet')), contains('1,400'));
      expect(find.byKey(const Key('noItemCost')), findsOneWidget);
      expect(find.textContaining('Rs 1,000 of sales'), findsOneWidget);
      expect(find.text('Basmati rice 5kg'), findsOneWidget);
      expect(find.text('4 sold · Rs 100 each'), findsOneWidget);
      // Next is off for this month; going back shows an empty month.
      expect(
        tester
            .widget<IconButton>(find.byKey(const Key('profitNext')))
            .onPressed,
        isNull,
      );
      await tester.tap(find.byKey(const Key('profitPrev')));
      await Harness.settle(tester);
      await tester.pumpAndSettle();
      expect(amountIn(const Key('pNet')), contains('0'));
      expect(find.byKey(const Key('noItemCost')), findsNothing);
      expect(
        find.text(
          'Sell products with a buy price to see which ones earn the most',
        ),
        findsOneWidget,
      );
      await h.dispose(tester);
    },
    timeout: const Timeout(Duration(seconds: 120)),
  );
}
