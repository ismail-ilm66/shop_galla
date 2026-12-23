import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shop_galla/core/domain/party_kind.dart';
import 'package:shop_galla/data/db/app_database.dart';
import 'package:shop_galla/data/repositories/ledger_repository.dart';
import 'package:shop_galla/features/khata/data/khata_queries.dart';

import '../helpers/harness.dart';

void main() {
  setUp(() {});

  testWidgets('Home shows totals and parties and updates by itself', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final h = await Harness.pumpNew(tester);
    late int imran;
    await h.run(tester, () async {
      imran = await h.shop.addParty(
        businessId: h.businessId,
        kind: PartyKind.customer,
        name: 'Imran Butt',
        openingBalance: 225000,
      );
      await h.shop.addParty(
        businessId: h.businessId,
        kind: PartyKind.supplier,
        name: 'Usman Traders',
        openingBalance: 680000,
      );
    });
    await h.start(tester);
    expect(find.text('Imran Butt'), findsOneWidget);
    expect(find.text('Customers · 1'), findsOneWidget);
    expect(find.text('Rs 2,250'), findsWidgets);

    // A write anywhere updates Home with no refresh (brief rule 3).
    await h.run(
      tester,
      () => h.ledger.addEntry(
        EntryDraft(
          businessId: h.businessId,
          partyId: imran,
          kind: EntryKind.gave,
          amount: 120000,
          date: DateTime.now(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Rs 3,450'), findsWidgets);
    expect(find.textContaining('Gave Rs 1,200'), findsOneWidget);

    await tester.tap(find.text('Suppliers · 1'));
    await tester.pumpAndSettle();
    expect(find.text('Usman Traders'), findsOneWidget);
    expect(find.text('To pay'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('Nothing matches your search'), findsOneWidget);
    await h.dispose(tester);
  });

  test('FIFO dues aging', () async {
    final h = await Harness.create();
    final q = KhataQueries(h.db);
    final now = DateTime(2026, 12, 22);
    final p = await h.shop.addParty(
      businessId: h.businessId,
      kind: PartyKind.customer,
      name: 'Faisal',
    );
    Future<void> add(EntryKind k, int a, int daysAgo) => h.ledger.addEntry(
      EntryDraft(
        businessId: h.businessId,
        partyId: p,
        kind: k,
        amount: a,
        date: now.subtract(Duration(days: daysAgo)),
        accountId: k == EntryKind.got ? 1 : null,
      ),
    );
    await add(EntryKind.gave, 1000, 90); // oldest, paid first
    await add(EntryKind.gave, 2000, 45);
    await add(EntryKind.gave, 3000, 5);
    await add(EntryKind.got, 1500, 2); // clears 1000 + 500 of the 45-day one
    final d = await q.watchDuesByAge(h.businessId, now).first;
    expect(d.over60, 0);
    expect(d.days31to60, 1500);
    expect(d.upTo30, 3000);
    expect(d.total, 4500);
    await h.db.close();
  });
}
