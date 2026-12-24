import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shop_galla/app/router.dart';
import 'package:shop_galla/core/domain/party_kind.dart';
import 'package:shop_galla/data/db/app_database.dart';
import 'package:shop_galla/data/repositories/product_repository.dart';
import 'package:shop_galla/features/entries/presentation/success_screen.dart';
import 'package:shop_galla/features/scan/presentation/complete_bill_screen.dart';
import 'package:shop_galla/features/scan/presentation/hand_bill_screen.dart';

import '../helpers/harness.dart';
import 'add_entry_test.dart' show keys;
import 'bill_test.dart' show go, save;

Future<void> closeSuccess(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 4));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'supplier bill typed in, then completed later',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final h = await Harness.pumpNew(tester);
      late int usman, ghee;
      await h.run(tester, () async {
        ghee = await ProductRepository(h.db).add(
          h.businessId,
          const ProductDraft(
            name: 'Ghee 1kg pouch',
            unitPrice: 56000,
            buyPrice: 52000,
            stock: 1000,
          ),
        );
        usman = await h.shop.addParty(
          businessId: h.businessId,
          kind: PartyKind.supplier,
          name: 'Usman Traders',
        );
      });
      await h.start(tester);
      final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
      unawaited(router.push(Routes.party(usman)));
      await Harness.settle(tester);
      await tester.pumpAndSettle();

      // Scan bill → no camera here → Type it instead.
      await go(tester, find.byKey(const Key('ledgerScan')));
      await go(tester, find.byKey(const Key('scanType')));
      expect(find.byType(HandBillScreen), findsOneWidget);
      expect(find.text('Type the bill total'), findsOneWidget);
      expect(find.text('Usman Traders'), findsOneWidget);
      await keys(tester, '7450');
      expect(find.text('Bought Rs 7,450'), findsOneWidget);
      await save(tester, find.byKey(const Key('handSave')));
      expect(find.byType(SuccessScreen), findsOneWidget);
      final bill = (await h.db.select(h.db.entries).get()).single;
      expect(
        (bill.kind, bill.partyId, bill.amount, bill.detailsStatus),
        (EntryKind.bought, usman, 745000, DetailsStatus.pending),
      );
      await closeSuccess(tester);

      unawaited(router.push(Routes.billsToComplete));
      await Harness.settle(tester);
      await tester.pumpAndSettle();
      expect(find.text('Bills to complete · 1'), findsOneWidget);
      await go(tester, find.byKey(ValueKey('pendingBill${bill.id}')));
      expect(find.byType(CompleteBillScreen), findsOneWidget);

      await tester.enterText(find.byKey(const Key('detailSearch')), 'ghee');
      await tester.pump();
      await go(tester, find.byKey(ValueKey('billAdd$ghee')));
      await go(tester, find.byKey(ValueKey('billMore$ghee')));
      expect(
        find.text('Items Rs 1,040 of bill total Rs 7,450'),
        findsOneWidget,
      );
      expect(find.text('Rs 6,410 left'), findsOneWidget);

      // Not in Products yet: added there, price asked.
      await tester.enterText(find.byKey(const Key('detailSearch')), 'Tea 950g');
      await tester.pump();
      await go(tester, find.byKey(const Key('detailAddNew')));
      await tester.enterText(
        find.descendant(
          of: find.byKey(const Key('linePrice')),
          matching: find.byType(TextField),
        ),
        '1250',
      );
      await tester.pump();
      await go(tester, find.byKey(const Key('lineSave')));
      expect(
        find.text('Items Rs 2,290 of bill total Rs 7,450'),
        findsOneWidget,
      );

      await go(tester, find.byKey(const Key('detailSave')));
      expect(find.text('Bill details saved'), findsOneWidget);
      expect(find.byKey(const Key('noBillsWaiting')), findsOneWidget);
      final done = (await h.db.select(h.db.entries).get()).single;
      expect(
        (done.amount, done.detailsStatus),
        (745000, DetailsStatus.complete),
      );
      final products = await h.db.select(h.db.products).get();
      final g = products.firstWhere((p) => p.id == ghee);
      final tea = products.firstWhere((p) => p.name == 'Tea 950g');
      expect((g.stock, g.buyPrice), (3000, 52000));
      expect(tea.buyPrice, 125000);
      await tester.pump(const Duration(seconds: 5));
      await h.dispose(tester);
    },
    timeout: const Timeout(Duration(seconds: 120)),
  );

  testWidgets(
    'cash sale, and a supplier bill paid at the counter',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final h = await Harness.pumpNew(tester);
      final usman = await h.run(
        tester,
        () => h.shop.addParty(
          businessId: h.businessId,
          kind: PartyKind.supplier,
          name: 'Usman Traders',
        ),
      );
      await h.start(tester);
      final router = GoRouter.of(tester.element(find.byType(Scaffold).first));

      unawaited(router.push(Routes.handBill));
      await Harness.settle(tester);
      await tester.pumpAndSettle();
      await go(tester, find.byKey(const Key('handcashSale')));
      expect(find.byKey(const Key('handParty')), findsNothing);
      expect(find.byKey(const Key('handPaid')), findsNothing);
      await keys(tester, '5200');
      expect(find.text('Cash sale Rs 5,200'), findsOneWidget);
      await save(tester, find.byKey(const Key('handSave')));
      final e = (await h.db.select(h.db.entries).get()).single;
      expect(
        (e.kind, e.isSale, e.partyId, e.detailsStatus),
        (EntryKind.cashIn, true, null, DetailsStatus.pending),
      );
      expect(e.accountId, isNotNull);
      await closeSuccess(tester);

      unawaited(router.push(Routes.handBill));
      await Harness.settle(tester);
      await tester.pumpAndSettle();
      await keys(tester, '1000');
      await go(tester, find.byKey(const Key('handPaid')));
      await save(tester, find.byKey(ValueKey('pickCustomer$usman')));
      final all = await h.db.select(h.db.entries).get();
      expect(all.skip(1).map((e) => (e.kind, e.amount, e.detailsStatus)), [
        (EntryKind.bought, 100000, DetailsStatus.pending),
        (EntryKind.paid, 100000, DetailsStatus.none),
      ]);
      final p = await (h.db.select(
        h.db.parties,
      )..where((p) => p.id.equals(usman))).getSingle();
      expect(p.balance, 0, reason: 'paid at the counter nets to zero');
      await closeSuccess(tester);
      await h.dispose(tester);
    },
    timeout: const Timeout(Duration(seconds: 120)),
  );
}
