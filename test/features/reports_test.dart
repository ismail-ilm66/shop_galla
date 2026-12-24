import 'package:archive/archive.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shop_galla/core/domain/party_kind.dart';
import 'package:shop_galla/core/share/share_service.dart';
import 'package:shop_galla/data/db/app_database.dart';
import 'package:shop_galla/data/repositories/entry_draft.dart';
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
      final names = tester
          .widgetList<ListTile>(find.byType(ListTile))
          .map((t) => (t.title! as Text).data)
          .toList();
      expect(names, ['Faisal Kiryana', 'Sana Bakery', 'Imran Butt']);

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
}
