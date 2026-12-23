import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shop_galla/app/router.dart';
import 'package:shop_galla/core/domain/party_kind.dart';
import 'package:shop_galla/data/db/app_database.dart';
import 'package:shop_galla/data/repositories/entry_draft.dart';
import 'package:shop_galla/features/parties/data/ledger_queries.dart';
import 'package:shop_galla/features/parties/presentation/ledger_screen.dart';

import '../helpers/harness.dart';

void main() {
  test('running balance survives paging and deletes', () async {
    final h = await Harness.create();
    final id = await h.shop.addParty(
      businessId: h.businessId,
      kind: PartyKind.customer,
      name: 'Imran Butt',
      openingBalance: 100000,
      openingDate: DateTime(2026, 12),
    );
    Future<int> add(EntryKind k, int v, int day) => h.ledger.addEntry(
      EntryDraft(
        businessId: h.businessId,
        partyId: id,
        kind: k,
        amount: v,
        date: DateTime(2026, 12, day),
      ),
    );
    await add(EntryKind.gave, 50000, 2); // 1,500
    final mid = await add(EntryKind.got, 20000, 3); // 1,300
    for (var d = 4; d < 64; d++) {
      await add(EntryKind.gave, 1000, d); // +10 each, 60 rows
    }
    final q = LedgerQueries(h.db);
    var page = await q.watchLedger(id, 50).first;
    expect(page.rows, hasLength(50));
    expect(page.hasMore, isTrue);
    expect(page.rows.first.running, 130000 + 60000);
    page = await q.watchLedger(id, 100).first;
    expect(page.hasMore, isFalse);
    expect(page.rows, hasLength(63));
    expect(page.rows.last.running, 100000);
    expect(page.rows[page.rows.length - 3].running, 130000);

    await h.ledger.deleteEntry(mid);
    page = await q.watchLedger(id, 100).first;
    expect(page.rows.first.running, 150000 + 60000);
    final p = await (h.db.select(
      h.db.parties,
    )..where((t) => t.id.equals(id))).getSingle();
    expect(p.balance, page.rows.first.running);
    await h.db.close();
  });

  testWidgets('customer ledger shows columns, balance and updates live', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final h = await Harness.pumpNew(tester);
    final id = await h.run(
      tester,
      () => h.shop.addParty(
        businessId: h.businessId,
        kind: PartyKind.customer,
        name: 'Imran Butt',
        phone: '+923014455812',
        openingBalance: 225000,
      ),
    );
    await h.start(tester);
    await tester.tap(find.text('Imran Butt'));
    await tester.pumpAndSettle();
    expect(find.byType(LedgerScreen), findsOneWidget);
    expect(find.text('Imran will give you'), findsOneWidget);
    expect(find.text('Rs 2,250'), findsWidgets);
    expect(find.text('YOU GAVE'), findsOneWidget);
    expect(find.text('Opening balance'), findsOneWidget);

    await h.run(
      tester,
      () => h.ledger.addEntry(
        EntryDraft(
          businessId: h.businessId,
          partyId: id,
          kind: EntryKind.got,
          amount: 200000,
          date: DateTime.now(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Rs 250'), findsWidgets);
    expect(find.text('Payment'), findsOneWidget);

    // You gave → add-entry route.
    await tester.tap(find.byKey(const Key('ledgerOutButton')));
    await tester.pumpAndSettle();
    final router = GoRouter.of(tester.element(find.byType(Scaffold).last));
    expect(router.state.matchedLocation, Routes.addEntry(id, EntryKind.gave));
    await h.dispose(tester);
  });

  testWidgets('supplier ledger and delete pops back home', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final h = await Harness.pumpNew(tester);
    final id = await h.run(
      tester,
      () => h.shop.addParty(
        businessId: h.businessId,
        kind: PartyKind.supplier,
        name: 'Usman Traders',
      ),
    );
    await h.run(
      tester,
      () => h.ledger.addEntry(
        EntryDraft(
          businessId: h.businessId,
          partyId: id,
          kind: EntryKind.bought,
          amount: 680000,
          date: DateTime.now(),
          billNo: '26139',
        ),
      ),
    );
    await h.start(tester);
    final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
    unawaited(router.push(Routes.party(id)));
    await tester.pumpAndSettle();
    expect(find.text("You'll give Usman Traders"), findsOneWidget);
    expect(find.text('BOUGHT'), findsOneWidget);
    expect(find.text('Bought this month'), findsOneWidget);
    expect(find.text('Bought maal'), findsWidgets);

    await tester.tap(find.byTooltip('More options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    // Run the confirm tap with real async so the database write and the
    // stream update both land.
    await tester.runAsync(() async {
      await tester.tap(find.widgetWithText(TextButton, 'Delete'));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();
    expect(find.byType(LedgerScreen), findsNothing);
    await h.dispose(tester);
  });
}
