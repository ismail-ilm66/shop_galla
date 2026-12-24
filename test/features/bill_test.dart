import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shop_galla/app/router.dart';
import 'package:shop_galla/core/domain/party_kind.dart';
import 'package:shop_galla/data/db/app_database.dart';
import 'package:shop_galla/data/repositories/product_repository.dart';
import 'package:shop_galla/features/bill/presentation/bill_screen.dart';
import 'package:shop_galla/features/entries/presentation/success_screen.dart';

import '../helpers/harness.dart';

/// A save that ends on the Success screen (which closes itself after 3 s,
/// so no pumpAndSettle).
Future<void> save(WidgetTester tester, Finder f) async {
  await Harness.tapAndSettle(tester, f);
  await Harness.settle(tester);
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> go(WidgetTester tester, Finder f) async {
  if (f.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      f,
      200,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await Harness.tapAndSettle(tester, f);
  await Harness.settle(tester);
  await tester.pumpAndSettle();
}

String amountIn(WidgetTester tester, Key k) => tester
    .widgetList<RichText>(
      find.descendant(of: find.byKey(k), matching: find.byType(RichText)),
    )
    .map((t) => t.text.toPlainText())
    .join(' ');

class Seed {
  late int imran, oil, atta, daal;
}

Future<Seed> seed(Harness h, WidgetTester tester, {int? limit}) async {
  final s = Seed();
  await h.run(tester, () async {
    final repo = ProductRepository(h.db);
    s.oil = await repo.add(
      h.businessId,
      const ProductDraft(
        name: 'Canola oil 4.5L bottle',
        unitPrice: 315000,
        buyPrice: 298300,
        stock: 4000,
      ),
    );
    s.atta = await repo.add(
      h.businessId,
      const ProductDraft(name: 'Atta 10kg', unitPrice: 118000, stock: 15000),
    );
    s.daal = await repo.add(
      h.businessId,
      const ProductDraft(name: 'Daal masoor', unit: 'kg'),
    );
    s.imran = await h.shop.addParty(
      businessId: h.businessId,
      kind: PartyKind.customer,
      name: 'Imran Butt',
      creditLimit: limit,
    );
  });
  return s;
}

void main() {
  testWidgets(
    'bill from the ledger: stepper, priced line, udhaar, stock',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final h = await Harness.pumpNew(tester);
      final s = await seed(h, tester);
      await h.start(tester);
      final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
      unawaited(router.push(Routes.party(s.imran)));
      await Harness.settle(tester);
      await tester.pumpAndSettle();
      await go(tester, find.byTooltip('More options'));
      await go(tester, find.byKey(const Key('ledgerNewBill')));
      expect(find.byType(BillScreen), findsOneWidget);
      expect(find.text('Imran Butt'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('billSearch')), 'can');
      await tester.pump();
      expect(find.text('Atta 10kg'), findsNothing);
      await go(tester, find.byKey(ValueKey('billAdd${s.oil}')));
      await tester.enterText(find.byKey(const Key('billSearch')), '');
      await tester.pump();
      await go(tester, find.byKey(ValueKey('billAdd${s.atta}')));
      await go(tester, find.byKey(ValueKey('billMore${s.atta}')));
      await go(tester, find.byKey(ValueKey('billMore${s.atta}')));
      expect(
        tester.widget<Text>(find.byKey(ValueKey('billQty${s.atta}'))).data,
        '3',
      );
      // No price yet: the line sheet asks, with half a kilo.
      await go(tester, find.byKey(ValueKey('billAdd${s.daal}')));
      await tester.enterText(find.byKey(const Key('lineQty')), '0.5');
      await tester.enterText(
        find.descendant(
          of: find.byKey(const Key('linePrice')),
          matching: find.byType(TextField),
        ),
        '300',
      );
      await tester.pump();
      await go(tester, find.byKey(const Key('lineSave')));
      expect(find.text('IN THIS BILL · 3'), findsOneWidget);
      // 3,150 + 3 × 1,180 + ½ × 300 = 6,840.
      expect(amountIn(tester, const Key('billTotal')), contains('6,840'));
      expect(find.text('Add Rs 6,840 to khata'), findsOneWidget);

      await save(tester, find.byKey(const Key('billUdhaar')));
      expect(find.byType(SuccessScreen), findsOneWidget);

      final e = (await h.db.select(h.db.entries).get()).last;
      expect((e.kind, e.partyId, e.amount), (EntryKind.gave, s.imran, 684000));
      final items = await h.db.select(h.db.entryItems).get();
      expect(
        items.map((i) => (i.name, i.qty, i.unitPrice, i.total, i.unitCost)),
        [
          ('Canola oil 4.5L bottle', 1000, 315000, 315000, 298300),
          ('Atta 10kg', 3000, 118000, 354000, null),
          ('Daal masoor', 500, 30000, 15000, null),
        ],
      );
      final products = {
        for (final p in await h.db.select(h.db.products).get()) p.id: p,
      };
      expect(products[s.oil]!.stock, 3000);
      expect(products[s.atta]!.stock, 12000);
      expect(products[s.daal]!.unitPrice, 30000, reason: 'learns the price');
      final party = await (h.db.select(
        h.db.parties,
      )..where((p) => p.id.equals(s.imran))).getSingle();
      expect(party.balance, 684000);
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      await h.dispose(tester);
    },
    timeout: const Timeout(Duration(seconds: 120)),
  );

  testWidgets(
    'walk-in: cash sale; udhaar asks for a customer; over limit',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final h = await Harness.pumpNew(tester);
      final s = await seed(h, tester, limit: 500000);
      await h.start(tester);
      final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
      unawaited(router.push(Routes.products));
      await Harness.settle(tester);
      await tester.pumpAndSettle();
      await go(tester, find.byKey(const Key('productsNewBill')));
      expect(find.text('Walk-in'), findsOneWidget);
      await go(tester, find.byKey(ValueKey('billAdd${s.atta}')));
      await save(tester, find.byKey(const Key('billCashSale')));
      expect(find.byType(SuccessScreen), findsOneWidget);
      var e = (await h.db.select(h.db.entries).get()).last;
      expect(
        (e.kind, e.isSale, e.partyId, e.amount),
        (EntryKind.cashIn, true, null, 118000),
      );

      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      // A new walk-in bill: udhaar needs a customer; 2 bottles cross the
      // Rs 5,000 limit.
      unawaited(router.push(Routes.bill()));
      await Harness.settle(tester);
      await tester.pumpAndSettle();
      await go(tester, find.byKey(ValueKey('billAdd${s.oil}')));
      await go(tester, find.byKey(ValueKey('billMore${s.oil}')));
      await go(tester, find.byKey(const Key('billUdhaar')));
      await go(tester, find.byKey(ValueKey('pickCustomer${s.imran}')));
      expect(find.byKey(const Key('giveAnyway')), findsOneWidget);
      expect(find.byKey(const Key('giveUpToLimit')), findsNothing);
      await save(tester, find.byKey(const Key('giveAnyway')));
      expect(find.byType(SuccessScreen), findsOneWidget);
      e = (await h.db.select(h.db.entries).get()).last;
      expect((e.kind, e.partyId, e.amount), (EntryKind.gave, s.imran, 630000));
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      await h.dispose(tester);
    },
    timeout: const Timeout(Duration(seconds: 120)),
  );
}
